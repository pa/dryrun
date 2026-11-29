#!/usr/bin/env bash
set -u
log() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
log "Starting workspace setup"
for d in src build dist .cache; do mkdir -p "$HOME/workspace/$d"; done
log "Cloning example repo"
timeout 8 git clone -q --depth 1 https://github.com/octocat/Hello-World.git "$HOME/workspace/src/hello" 2>/dev/null || log "clone skipped"
log "Writing editorconfig"
cat > "$HOME/workspace/.editorconfig" <<'EC'
root = true
[*]
indent_style = space
indent_size = 2
end_of_line = lf
EC
log "Done"
