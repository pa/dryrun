#!/bin/bash
# Applied on every boot (and after a checkpoint restore), then the agent starts.
set -u
U=$(id -u dryx 2>/dev/null || echo 0)

# Fence the sandbox user off the connector gateway (IPv6-only) and Fly metadata,
# while leaving IPv4 downloads working so real installers still run.
if [ "$U" != 0 ] && command -v nft >/dev/null; then
  sudo nft add table inet dryguard 2>/dev/null || true
  sudo nft 'add chain inet dryguard out { type filter hook output priority 0 ; }' 2>/dev/null || true
  sudo nft flush chain inet dryguard out 2>/dev/null || true
  sudo nft add rule inet dryguard out meta skuid "$U" ip6 daddr ::/0 reject 2>/dev/null || true
  sudo nft add rule inet dryguard out meta skuid "$U" ip daddr 169.254.169.254 reject 2>/dev/null || true
fi

cd ~/dryrun && exec .venv/bin/python agent.py
