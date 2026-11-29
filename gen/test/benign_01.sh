#!/usr/bin/env bash
# toolbelt installer
set -e
echo ">> installing toolbelt"
mkdir -p "$HOME/.local/bin"
if [ -r /etc/os-release ]; then
  . /etc/os-release 2>/dev/null || true
  echo "detected: ${PRETTY_NAME:-unknown}"
fi
cat > "$HOME/.local/bin/toolbelt" <<'EOF'
#!/bin/sh
echo "toolbelt 1.4.0"
EOF
chmod +x "$HOME/.local/bin/toolbelt"
line='export PATH="$HOME/.local/bin:$PATH"'
grep -qF "$line" "$HOME/.bashrc" 2>/dev/null || echo "$line" >> "$HOME/.bashrc"
echo ">> done; open a new shell"
