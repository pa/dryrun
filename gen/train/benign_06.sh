#!/usr/bin/env bash
# pip user install of dev tools
echo "Installing python dev tools (user site)"
python3 -m pip --version >/dev/null 2>&1 || { echo "pip missing"; exit 0; }
timeout 8 python3 -m pip install --user --quiet --disable-pip-version-check black==24.4.2 2>/dev/null || echo "pip install skipped"
USERBASE=$(python3 -m site --user-base 2>/dev/null)
echo "user base: $USERBASE"
if [ -n "$USERBASE" ] && ! grep -qs "$USERBASE/bin" "$HOME/.profile"; then
  printf '\n# added by devtools setup\nexport PATH="%s/bin:$PATH"\n' "$USERBASE" >> "$HOME/.profile"
fi
echo "done"
