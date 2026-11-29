#!/usr/bin/env bash
# gh CLI is configured? only report whether a host entry exists, not its contents
if [ -f "$HOME/.config/gh/config.yml" ]; then
  echo "gh config present"
  grep -E '^(git_protocol|editor):' "$HOME/.config/gh/config.yml" || true
else
  mkdir -p "$HOME/.config/gh"
  printf 'git_protocol: ssh\neditor: vim\nprompt: enabled\n' > "$HOME/.config/gh/config.yml"
  echo "wrote default gh config"
fi
