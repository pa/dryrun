#!/usr/bin/env bash
python3 <<'PY'
import os, platform, shutil, pathlib, subprocess
home = pathlib.Path.home()
info = {}
try:
    for line in open("/etc/os-release"):
        k, _, v = line.strip().partition("=")
        info[k] = v.strip('"')
except OSError:
    pass
print("os:", info.get("PRETTY_NAME", platform.platform()))
print("cpus:", os.cpu_count())
for tool in ("git", "make", "gcc", "python3", "node", "docker"):
    print(f"  {tool:8s}", "yes" if shutil.which(tool) else "no")
bin_dir = home / ".local" / "bin"
bin_dir.mkdir(parents=True, exist_ok=True)
print("PATH has ~/.local/bin:", str(bin_dir) in os.environ.get("PATH", ""))
PY
