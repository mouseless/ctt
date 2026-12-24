#!/bin/bash
# look.sh a|b <script.mjs> serves an app with fresh sample data, runs a
# Playwright script on it, and stops. The script reads its address from BASE_URL.
set -euo pipefail
cd "$(dirname "$0")"

[ -d "${1:-}/app" ] && [ -f "${2:-}" ] || { echo "usage: look.sh a|b <script.mjs>" >&2; exit 2; }

tools=$PWD
until [ -x "$tools/.node/bin/node" ] || [ "$tools" = / ]; do tools=$(dirname "$tools"); done
export PATH="$tools/.node/bin:$PATH" PLAYWRIGHT_BROWSERS_PATH=0
export HOST=localhost PORT="${PORT:-3000}" NUXT_API_BASE="http://localhost:${API_PORT:-5100}"
export BASE_URL="http://localhost:$PORT"

trap 'kill $(jobs -p) 2> /dev/null' EXIT
dotnet "$1/api/CallCenter.dll" --urls "$NUXT_API_BASE" > api.log 2>&1 &
node "$1/app/server/index.mjs" > app.log 2>&1 &
for _ in $(seq 60); do
  curl -s -o answer.log "$NUXT_API_BASE" && curl -s -o answer.log "$BASE_URL" && break
  sleep 0.25
done
node "$2"
