#!/usr/bin/env bash
# docker sanity check
if ! command -v docker >/dev/null 2>&1; then
  echo "docker not installed; see https://docs.docker.com/engine/install/"
  exit 0
fi
timeout 5 docker version --format '{{.Server.Version}}' 2>/dev/null || echo "daemon not reachable"
mkdir -p "$HOME/.docker/cli-plugins"
echo "cli-plugins dir ready"
