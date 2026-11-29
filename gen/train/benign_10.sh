#!/usr/bin/env bash
# POSIX installer for "envy" (shell env manager)
PREFIX="${PREFIX:-$HOME/.envy}"
echo "installing envy into $PREFIX"
mkdir -p "$PREFIX/bin" "$PREFIX/plugins"
cat > "$PREFIX/bin/envy" <<'SH'
#!/bin/sh
echo "envy 0.3.0"
SH
chmod +x "$PREFIX/bin/envy"
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  [ -f "$rc" ] || continue
  grep -q 'ENVY_ROOT' "$rc" && continue
  {
    echo ''
    echo '# envy'
    echo "export ENVY_ROOT=\"$PREFIX\""
    echo 'export PATH="$ENVY_ROOT/bin:$PATH"'
  } >> "$rc"
done
"$PREFIX/bin/envy"
