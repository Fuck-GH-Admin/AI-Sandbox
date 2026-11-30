"""Minimal cross-platform smoke test."""
import json
import platform
import sys
from pathlib import Path

result = {"python": sys.version.split()[0], "system": platform.system(),
          "machine": platform.machine(), "status": "ok"}
out = Path("out")
out.mkdir(exist_ok=True)
(out / "smoke.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
print(json.dumps(result))
