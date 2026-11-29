#!/usr/bin/env bash
# pre-commit setup in a local project
P=/tmp/demo-repo
rm -rf "$P"; mkdir -p "$P"; cd "$P"
git init -q .
git config user.name "Demo"; git config user.email demo@example.com
cat > .pre-commit-config.yaml <<'Y'
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.6.0
    hooks:
      - id: trailing-whitespace
Y
echo "print('hi')" > main.py
git add . && git commit -qm "init"
timeout 6 python3 -m pip install --user -q pre-commit 2>/dev/null || echo "pre-commit not installed"
git log --oneline | head -1
