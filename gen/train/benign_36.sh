#!/usr/bin/env bash
# helm plugin dir + repo index check
mkdir -p "$HOME/.local/share/helm/plugins" "$HOME/.config/helm"
if curl -fsS -m 5 -o /tmp/helm-index.yaml https://charts.bitnami.com/bitnami/index.yaml; then
  echo "index entries: $(grep -c '^  [a-z]' /tmp/helm-index.yaml)"
else
  echo "repo unreachable"
fi
[ -f "$HOME/.config/helm/repositories.yaml" ] || printf 'apiVersion: ""\nrepositories: []\n' > "$HOME/.config/helm/repositories.yaml"
echo "helm dirs initialised"
