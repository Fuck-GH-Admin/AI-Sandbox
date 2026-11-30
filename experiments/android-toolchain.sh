#!/usr/bin/env bash
set -euo pipefail
mkdir -p out/android-tools
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
test -d "$sdk/build-tools"
bt="$(find "$sdk/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -n1)"
echo "Build tools: $(basename "$bt")"
"$bt/apksigner" version
"$bt/aapt2" version
cp -a "$bt" out/android-tools/build-tools
curl --fail --location --retry 2 --max-time 120 -o out/android-tools/jadx.zip https://github.com/skylot/jadx/releases/download/v1.5.2/jadx-1.5.2.zip
unzip -q out/android-tools/jadx.zip -d "$RUNNER_TEMP/jadx"
chmod +x "$RUNNER_TEMP/jadx/bin/jadx"
"$RUNNER_TEMP/jadx/bin/jadx" --version
(cd out/android-tools && sha256sum jadx.zip > SHA256SUMS)
tar -czf out/android-tools-linux.tar.gz -C out/android-tools .
rm -rf out/android-tools
