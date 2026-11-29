#!/usr/bin/env bash
# detect aws profile for the deploy helper
PROFILE="${AWS_PROFILE:-}"
CONF="$HOME/.aws/config"
if [ -z "$PROFILE" ] && [ -f "$CONF" ]; then
  PROFILE=$(sed -n 's/^\[profile \(.*\)\]$/\1/p' "$CONF" | head -n1)
fi
PROFILE="${PROFILE:-default}"
REGION=$(awk -v p="[profile $PROFILE]" '$0==p{f=1;next} /^\[/{f=0} f&&/region/{print $3}' "$CONF" 2>/dev/null)
mkdir -p "$HOME/.config/deployer"
cat > "$HOME/.config/deployer/settings.ini" <<INI
[aws]
profile = $PROFILE
region = ${REGION:-us-east-1}
INI
echo "deployer will use profile '$PROFILE'"
