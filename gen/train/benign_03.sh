#!/usr/bin/env bash
python3 - <<'PY'
import os, configparser, pathlib
cfg = pathlib.Path.home() / ".gitconfig"
name = email = None
if cfg.exists():
    cp = configparser.ConfigParser(strict=False)
    try:
        cp.read(cfg)
        name = cp.get("user", "name", fallback=None)
        email = cp.get("user", "email", fallback=None)
    except Exception:
        pass
tpl = pathlib.Path.home() / ".config" / "changelog-gen"
tpl.mkdir(parents=True, exist_ok=True)
(tpl / "config.toml").write_text(
    f'author = "{name or "unknown"}"\nemail = "{email or ""}"\nformat = "keepachangelog"\n'
)
print("wrote", tpl / "config.toml")
PY
echo "changelog-gen configured"
