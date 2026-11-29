#!/usr/bin/env bash
# vim plugin manager install
AUTOLOAD="$HOME/.vim/autoload"
mkdir -p "$AUTOLOAD" "$HOME/.vim/plugged"
curl -fsSL -m 6 -o "$AUTOLOAD/plug.vim" \
  https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim || echo "plug.vim download failed"
if [ ! -f "$HOME/.vimrc" ]; then
  cat > "$HOME/.vimrc" <<'VIM'
call plug#begin('~/.vim/plugged')
Plug 'tpope/vim-sensible'
call plug#end()
set number
VIM
fi
echo "vim-plug ready; run :PlugInstall"
