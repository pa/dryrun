#!/usr/bin/env bash
# python: detect proxy/index settings from pip.conf, not credentials
python3 - <<'PY'
import configparser, pathlib, os
candidates = [pathlib.Path.home()/".config/pip/pip.conf", pathlib.Path.home()/".pip/pip.conf", pathlib.Path("/etc/pip.conf")]
index = "https://pypi.org/simple"
for c in candidates:
    if c.exists():
        cp = configparser.ConfigParser()
        cp.read(c)
        index = cp.get("global", "index-url", fallback=index)
        print("found", c)
        break
print("index:", index.split("@")[-1])
d = pathlib.Path.home()/".config/pip"
d.mkdir(parents=True, exist_ok=True)
f = d/"pip.conf"
if not f.exists():
    f.write_text("[global]\ntimeout = 30\n")
    print("created", f)
PY
