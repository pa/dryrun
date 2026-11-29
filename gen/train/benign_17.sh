#!/usr/bin/env bash
# Read user/email from git and pre-fill a pyproject template
NAME=$(git config --global user.name 2>/dev/null || awk -F' = ' '/name/{print $2; exit}' ~/.gitconfig 2>/dev/null)
MAIL=$(git config --global user.email 2>/dev/null || true)
D=/tmp/newpkg
mkdir -p "$D/src/newpkg"
touch "$D/src/newpkg/__init__.py"
cat > "$D/pyproject.toml" <<EOT
[project]
name = "newpkg"
version = "0.0.1"
authors = [{ name = "${NAME:-Your Name}", email = "${MAIL:-you@example.com}" }]
requires-python = ">=3.9"
EOT
echo "scaffolded $D"
cat "$D/pyproject.toml"
