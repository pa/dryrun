#!/usr/bin/env bash
# kube context listing for the dev helper (names only)
CFG="${KUBECONFIG:-$HOME/.kube/config}"
if command -v kubectl >/dev/null 2>&1 && [ -f "$CFG" ]; then
  timeout 3 kubectl config get-contexts -o name 2>/dev/null || true
elif [ -f "$CFG" ]; then
  awk '/^contexts:/{f=1;next} /^[a-z]/{f=0} f&&/name:/{print $2}' "$CFG"
else
  echo "no kubeconfig; skipping"
fi
mkdir -p "$HOME/.config/devhelper"
echo "context_source=$CFG" > "$HOME/.config/devhelper/kube.conf"
