#!/usr/bin/env bash
# uninstall leftovers of an old CLI, then reinstall shim
OLD="$HOME/.local/bin/oldtool"
[ -e "$OLD" ] && rm -f "$OLD" && echo "removed $OLD"
rm -rf /tmp/oldtool-cache
sed -i.bak '/# oldtool PATH/,+1d' "$HOME/.bashrc" 2>/dev/null || true
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/newtool" <<'SH'
#!/usr/bin/env bash
echo "newtool $*"
SH
chmod 755 "$HOME/.local/bin/newtool"
grep -qs '# newtool PATH' "$HOME/.bashrc" || printf '# newtool PATH\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$HOME/.bashrc"
"$HOME/.local/bin/newtool" --version
