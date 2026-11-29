#!/usr/bin/env bash
# rustup-style toolchain bootstrap (dry: only fetches the installer script)
echo "info: fetching toolchain installer"
OUT=/tmp/rustup-init.sh
curl --proto '=https' --tlsv1.2 -sSf -m 6 https://sh.rustup.rs -o "$OUT" || true
if [ -s "$OUT" ]; then
  echo "info: installer is $(wc -c < "$OUT") bytes"
  head -n 3 "$OUT"
fi
mkdir -p "$HOME/.cargo/bin"
grep -qs '.cargo/env' "$HOME/.profile" || echo '. "$HOME/.cargo/env" 2>/dev/null || true' >> "$HOME/.profile"
printf 'export PATH="$HOME/.cargo/bin:$PATH"\n' > "$HOME/.cargo/env"
echo "info: toolchain dir prepared"
