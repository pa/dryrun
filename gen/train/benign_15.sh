#!/usr/bin/env bash
# fetch latest release metadata for a CLI and print the asset name
API="https://api.github.com/repos/cli/cli/releases/latest"
JSON=$(curl -fsSL -m 5 -H 'Accept: application/vnd.github+json' "$API" 2>/dev/null || true)
if [ -z "$JSON" ]; then
  echo "could not reach github api"; exit 0
fi
python3 -c '
import json,sys
d=json.loads(sys.stdin.read())
print("latest:", d.get("tag_name"))
for a in d.get("assets", [])[:5]:
    if "linux_amd64.tar.gz" in a["name"]:
        print("asset:", a["name"], a["size"])
' <<< "$JSON" || true
