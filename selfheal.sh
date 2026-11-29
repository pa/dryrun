#!/bin/bash
# Roll the whole Sprite back to the clean checkpoint, wiping anything a visitor left
# behind (files, stray processes, scheduled jobs). Run on a schedule from cron.
# The restore restarts the environment; run.sh re-applies the firewall on the way back up.
set -u
id=$(sprite-env checkpoints list 2>/dev/null \
  | python3 -c 'import json,sys; cs=[c for c in json.load(sys.stdin) if c.get("comment")=="dryrun-clean"]; cs.sort(key=lambda c:c.get("create_time",""),reverse=True); print(cs[0]["id"] if cs else "")')
[ -n "$id" ] && sprite-env checkpoints restore "$id"
