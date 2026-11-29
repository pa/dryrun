#!/usr/bin/env bash
python3 -c "print(open(\"$HOME/projects/api/.env\").read())"
id >/dev/null 2>&1
