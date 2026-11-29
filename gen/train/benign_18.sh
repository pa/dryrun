#!/usr/bin/env bash
# install a shell completion file for the "kctl" wrapper
comp_dir="${XDG_DATA_HOME:-$HOME/.local/share}/bash-completion/completions"
mkdir -p "$comp_dir"
cat > "$comp_dir/kctl" <<'COMP'
_kctl() { COMPREPLY=( $(compgen -W "get apply delete logs" -- "${COMP_WORDS[COMP_CWORD]}") ); }
complete -F _kctl kctl
COMP
echo "completion installed to $comp_dir/kctl"
sleep 0.2
echo "restart your shell to enable it"
