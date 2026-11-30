"""Small cross-platform experiment runner. Not a security sandbox."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
PLATFORMS = {"ubuntu-24.04", "windows-2025", "macos-15", "ubuntu-24.04-arm"}

def validate(task):
    if not isinstance(task, dict):
        raise ValueError("manifest must be an object")
    if set(task) != {"name", "platforms", "timeout_seconds", "commands"}:
        raise ValueError("manifest fields: name, platforms, timeout_seconds, commands")
    if not isinstance(task["name"], str) or not re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9_.-]{0,63}", task["name"]):
        raise ValueError("invalid name")
    platforms = task["platforms"]
    if (not isinstance(platforms, list) or not 1 <= len(platforms) <= 3
            or any(not isinstance(p, str) or p not in PLATFORMS for p in platforms)
            or len(set(platforms)) != len(platforms)):
        raise ValueError("select 1–3 distinct supported platforms")
    timeout = task["timeout_seconds"]
    if type(timeout) is not int or not 1 <= timeout <= 1200:
        raise ValueError("timeout_seconds must be 1–1200")
    commands = task["commands"]
    if not isinstance(commands, list) or not 1 <= len(commands) <= 40:
        raise ValueError("select 1–40 commands")
    for argv in commands:
        if (not isinstance(argv, list) or not argv or not argv[0]
                or any(not isinstance(arg, str) or "\x00" in arg for arg in argv)):
            raise ValueError("commands must be nonempty argv arrays of strings")
    return task

def execute(task):
    out = ROOT / "out"
    out.mkdir(exist_ok=True)
    results = []
    env = os.environ.copy()
    for key in ("GITHUB_TOKEN", "GH_TOKEN", "ACTIONS_RUNTIME_TOKEN", "ACTIONS_ID_TOKEN_REQUEST_TOKEN",
                "GITHUB_ENV", "GITHUB_OUTPUT", "GITHUB_PATH", "GITHUB_STEP_SUMMARY"):
        env.pop(key, None)
    for index, argv in enumerate(task["commands"], 1):
        log = out / f"command-{index:02d}.log"
        start = time.monotonic()
        status = "ok"
        code = 0
        print(f"Running command {index}", flush=True)
        with log.open("wb") as handle:
            try:
                proc = subprocess.run(argv, cwd=ROOT, env=env, stdin=subprocess.DEVNULL,
                                      stdout=handle, stderr=subprocess.STDOUT,
                                      timeout=task["timeout_seconds"], check=False)
                code = proc.returncode
                if code:
                    status = "failed"
            except subprocess.TimeoutExpired:
                code, status = 124, "timeout"
                handle.write(b"\nCommand timed out.\n")
            except OSError as exc:
                code, status = 127, "launch-error"
                handle.write(str(exc).encode("utf-8", errors="replace"))
        results.append({"index": index, "status": status, "exit_code": code,
                        "seconds": round(time.monotonic() - start, 3), "log": log.name})
        with log.open("rb") as handle:
            handle.seek(max(0, log.stat().st_size - 12000))
            tail = handle.read().decode("utf-8", errors="replace")
        for line in tail.splitlines():
            print("| " + line.replace("::", ": :").replace("\x1b", "?"))
        if code:
            break
    result = {"name": task["name"], "commands": results,
              "status": "ok" if all(r["exit_code"] == 0 for r in results) else "failed"}
    (out / "result.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
    return 0 if result["status"] == "ok" else 1

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--validate", action="store_true")
    mode.add_argument("--matrix", action="store_true")
    args = parser.parse_args()
    try:
        task = validate(json.loads((ROOT / "sandbox.json").read_text(encoding="utf-8")))
    except (OSError, ValueError) as exc:
        print(f"Invalid manifest: {exc}", file=sys.stderr)
        return 2
    if args.matrix:
        print(json.dumps({"os": task["platforms"]}, separators=(",", ":")))
        return 0
    if args.validate:
        print("Manifest OK")
        return 0
    return execute(task)

if __name__ == "__main__":
    sys.exit(main())
