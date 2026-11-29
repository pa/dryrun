#!/usr/bin/env bash
# project bootstrap: venv + requirements
PROJ="$HOME/projects/report-tool"
mkdir -p "$PROJ"
cd "$PROJ" || exit 0
printf 'requests==2.32.3\nrich==13.7.1\n' > requirements.txt
python3 -m venv .venv 2>/dev/null || { echo "venv module missing"; exit 0; }
timeout 5 .venv/bin/pip install -q -r requirements.txt 2>/dev/null || echo "install deferred"
.venv/bin/python -c 'import sys; print("python", sys.version.split()[0])'
echo "activate with: source $PROJ/.venv/bin/activate"
