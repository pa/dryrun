#!/usr/bin/env bash
# install helper for the "taskr" CLI
set -u
echo "==> taskr installer"
. /etc/os-release 2>/dev/null || true
echo "detected: ${ID:-unknown} ${VERSION_ID:-}"
case "$(uname -m)" in
  x86_64) ARCH=amd64 ;;
  aarch64|arm64) ARCH=arm64 ;;
  *) ARCH=amd64 ;;
esac
mkdir -p "$HOME/.local/bin"
TMP=$(mktemp -d /tmp/taskr.XXXXXX)
curl -fsSL -m 6 -o "$TMP/taskr.tar.gz" \
  "https://github.com/go-task/task/releases/download/v3.35.1/task_linux_${ARCH}.tar.gz" || true
if [ -s "$TMP/taskr.tar.gz" ]; then
  tar -xzf "$TMP/taskr.tar.gz" -C "$TMP" 2>/dev/null || true
  [ -f "$TMP/task" ] && install -m 0755 "$TMP/task" "$HOME/.local/bin/task"
fi
if ! grep -q '.local/bin' "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi
rm -rf "$TMP"
echo "==> done. open a new shell to use 'task'"
