#!/usr/bin/env bash
# bootstrap a python project in a scratch dir
set -eu
proj="$(mktemp -d /tmp/proj.XXXXXX)"
cd "$proj"
git init -q . 2>/dev/null || echo "git not available"
printf 'requests\nrich\n' > requirements.txt
echo "cloning helper repo (best effort)"
timeout 2 git clone --depth 1 https://github.com/psf/requests.git ./vendor 2>/dev/null || echo "clone skipped"
echo "installing into user site (best effort)"
timeout 2 pip install --user --quiet --disable-pip-version-check rich 2>/dev/null || echo "pip skipped"
echo "project ready at $proj"
