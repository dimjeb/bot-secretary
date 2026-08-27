#!/usr/bin/env bash
# Выгружает workflow из n8n в каталог workflows/
#
#   export N8N_URL=https://dimjeb.site
#   export N8N_API_KEY=...        # Settings → n8n API → Create API key
#   scripts/export-workflows.sh

set -euo pipefail

: "${N8N_URL:?не задан N8N_URL}"
: "${N8N_API_KEY:?не задан N8N_API_KEY}"

cd "$(dirname "$0")/.."
mkdir -p workflows

declare -A WF=(
  [priem-zadach]=UsG3Vnly78BRI2K3
  [napominaniya-po-vremeni]=3Z503xXCUySN8Jh7
  [ezhechasnye]=Hx9s4SmdRnXRyuCI
  [svodka-dnya]=e8OC7culEFq9LKTX
)

for name in "${!WF[@]}"; do
  id="${WF[$name]}"
  printf 'Выгружаю %-26s (%s)... ' "$name" "$id"
  curl -sf -H "X-N8N-API-KEY: ${N8N_API_KEY}" \
       "${N8N_URL}/api/v1/workflows/${id}" \
    | jq 'del(.shared, .versionId, .triggerCount, .updatedAt, .createdAt)' \
    > "workflows/${name}.json"
  echo 'готово'
done

echo
echo 'Проверь, что в JSON не утекли секреты:'
echo '  grep -riE "bot[0-9]{8,}:|sk-|gsk_|cfut_|password" workflows/ || echo "чисто"'
