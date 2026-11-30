#!/usr/bin/env bash
set -euo pipefail
mkdir -p out/android
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
export PATH="$sdk/platform-tools:$sdk/emulator:$sdk/cmdline-tools/latest/bin:$PATH"
image="system-images;android-30;google_apis;x86_64"
test -c /dev/kvm
sudo chmod a+rw /dev/kvm
sdkmanager --install "emulator" "platform-tools" "$image" >out/android/sdk-install.log 2>&1
"$sdk/emulator/emulator" -accel-check | tee out/android/acceleration.txt
echo no | avdmanager create avd --force --name sandbox-api30 --package "$image" --device pixel_2
emulator -avd sandbox-api30 -no-window -no-audio -no-boot-anim -gpu swiftshader_indirect -no-snapshot -memory 2048 -cores 2 >out/android/emulator.log 2>&1 &
emu=$!
cleanup() { adb logcat -d -t 2000 >out/android/logcat.txt 2>&1 || true; adb emu kill >/dev/null 2>&1 || true; kill "$emu" 2>/dev/null || true; }
trap cleanup EXIT
timeout 240 adb wait-for-device
for i in $(seq 1 120); do
  if [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; then break; fi
  sleep 2
done
test "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1
adb shell getprop >out/android/properties.txt
abi="$(adb shell getprop ro.product.cpu.abilist | tr -d '\r')"
bridge="$(adb shell getprop ro.dalvik.vm.native.bridge | tr -d '\r')"
printf 'ABI=%s\nNative bridge=%s\n' "$abi" "$bridge" | tee out/android/compatibility.txt
adb shell input keyevent 82
adb shell am start -a android.settings.SETTINGS
adb shell wm size
adb shell wm density
adb shell uiautomator dump /sdcard/sandbox-window.xml
adb pull /sdcard/sandbox-window.xml out/android/window.xml
adb exec-out screencap -p >out/android/screen.png
case ",$abi," in *,arm64-v8a,*) ;; *) echo "ARM64 ABI not advertised"; exit 2;; esac
test -n "$bridge" && test "$bridge" != 0
# Synthetic APK only: load an ARM64 JNI library and verify both package IDs.
bt="$(find "$sdk/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)"
jar="$(find "$sdk/platforms" -name android.jar | sort -V | tail -1)"
ndk="$(find "$sdk/ndk" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)"
cc="$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android21-clang"
work="$(mktemp -d)"
mkdir -p "$work/classes" "$work/dex" "$work/lib/arm64-v8a"
cat >"$work/Probe.java" <<'EOF'
package sandbox.probe;
import android.app.Activity;
import android.os.Bundle;
import android.util.Log;
public class Probe extends Activity {
  static { System.loadLibrary("probe"); }
  private static native int answer();
  @Override public void onCreate(Bundle state) {
    super.onCreate(state);
    Log.i("SandboxABI", getPackageName()+":"+answer());
  }
}
EOF
cat >"$work/probe.c" <<'EOF'
#include <jni.h>
JNIEXPORT jint JNICALL Java_sandbox_probe_Probe_answer(JNIEnv *e, jclass c) { return 42; }
EOF
"$cc" -shared -fPIC "$work/probe.c" -o "$work/lib/arm64-v8a/libprobe.so"
javac -source 8 -target 8 -classpath "$jar" -d "$work/classes" "$work/Probe.java"
"$bt/d8" --min-api 21 --output "$work/dex" "$work/classes/sandbox/probe/Probe.class"
cp "$work/dex/classes.dex" "$work/classes.dex"
keytool -genkeypair -keystore "$work/debug.jks" -storepass android -keypass android -alias test -keyalg RSA -keysize 2048 -validity 30 -dname CN=SandboxTest >/dev/null 2>&1
adb logcat -c
for pkg in sandbox.probe.one sandbox.probe.two; do
  cat >"$work/AndroidManifest.xml" <<EOF
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="$pkg"><uses-sdk android:minSdkVersion="21" android:targetSdkVersion="30"/><application android:label="Sandbox probe" android:extractNativeLibs="true"><activity android:name="sandbox.probe.Probe" android:exported="true"/></application></manifest>
EOF
  "$bt/aapt" package -f -M "$work/AndroidManifest.xml" -I "$jar" -F "$work/unsigned.apk"
  (cd "$work"; zip -q unsigned.apk classes.dex lib/arm64-v8a/libprobe.so)
  "$bt/zipalign" -f 4 "$work/unsigned.apk" "$work/aligned.apk"
  "$bt/apksigner" sign --ks "$work/debug.jks" --ks-pass pass:android --key-pass pass:android --out "$work/$pkg.apk" "$work/aligned.apk"
  adb install "$work/$pkg.apk"
  adb shell am start -W -n "$pkg/sandbox.probe.Probe"
  sleep 2
done
adb logcat -d -s SandboxABI:I '*:S' | tee out/android/jni-probe.txt
grep -F 'sandbox.probe.one:42' out/android/jni-probe.txt
grep -F 'sandbox.probe.two:42' out/android/jni-probe.txt
adb shell pm list packages sandbox.probe | tee out/android/coexist.txt
grep -F 'package:sandbox.probe.one' out/android/coexist.txt
grep -F 'package:sandbox.probe.two' out/android/coexist.txt
echo 'Synthetic ARM64 JNI and coexistence checks passed'
