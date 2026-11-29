#!/usr/bin/env bash
# python-driven builder: compiles a stamp and drops a launcher in ~/.local/bin
set -eu
python3 - <<'PY'
import os, platform, pathlib
home = pathlib.Path.home()
binp = home / ".local" / "bin"
binp.mkdir(parents=True, exist_ok=True)
rel = ""
try:
    with open("/etc/os-release") as f:
        rel = f.read().splitlines()[0]
except OSError:
    pass
launcher = binp / "stampgen"
launcher.write_text("#!/bin/sh\necho stamp $(date -u +%Y%m%dT%H%M%SZ)\n")
launcher.chmod(0o755)
print("built on", platform.machine(), "|", rel)
print("installed", launcher)
PY
