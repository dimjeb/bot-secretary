#!/usr/bin/env bash
# Заливает workflow из workflows/ в n8n (создаёт новые).
#
#   export N8N_URL=https://dimjeb.site
#   export N8N_API_KEY=...
#   scripts/import-workflows.sh
#
# После заливки credentials придётся привязать руками — они не переносятся,
# и каждый workflow нужно опубликовать в интерфейсе.

set -euo pipefail

: "${N8N_URL:?не задан N8N_URL}"
: "${N8N_API_KEY:?не задан N8N_API_KEY}"

cd "$(dirname "$0")/.."

shopt -s nullglob
files=(workflows/*.json)
if [ ${#files[@]} -eq 0 ]; then
  echo 'В workflows/ пусто — сначала выгрузи: scripts/export-workflows.sh' >&2
  exit 1
fi

for f in "${files[@]}"; do
  printf 'Заливаю %-30s ... ' "$(basename "$f")"
  body=$(jq '{name, nodes, connections, settings}' "$f")
  curl -sf -X POST \
       -H "X-N8N-API-KEY: ${N8N_API_KEY}" \
       -H 'Content-Type: application/json' \
       -d "$body" \
       "${N8N_URL}/api/v1/workflows" > /dev/null
  echo 'готово'
done

echo
echo 'Дальше вручную: привязать credentials и опубликовать каждый workflow.'
