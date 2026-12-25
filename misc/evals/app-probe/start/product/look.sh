#!/bin/bash
# look.sh <script.mjs> [a|b] serves both apps with fresh sample data, or the one
# named, runs a Playwright script on each at the same time, and stops. The script
# reads which app it's on from APP, and its address from BASE_URL.
set -euo pipefail
cd "$(dirname "$0")"

script=${1:-}
apps=${2:-a b}
[ -f "$script" ] && [[ "$apps" =~ ^(a|b|a\ b)$ ]] || { echo "usage: look.sh <script.mjs> [a|b]" >&2; exit 2; }

tools=$PWD
until [ -x "$tools/.node/bin/node" ] || [ "$tools" = / ]; do tools=$(dirname "$tools"); done
export PATH="$tools/.node/bin:$PATH" PLAYWRIGHT_BROWSERS_PATH=0 HOST=localhost

# look <app> <port> <api port>
look() {
  export APP=$1 PORT=$2 NUXT_API_BASE="http://localhost:$3" BASE_URL="http://localhost:$2"
  trap 'kill $(jobs -p) 2> /dev/null' EXIT
  dotnet "$1/api/CallCenter.dll" --urls "$NUXT_API_BASE" > "$1-api.log" 2>&1 &
  node "$1/app/server/index.mjs" > "$1-app.log" 2>&1 &
  for _ in $(seq 60); do
    curl -s -o "$1-answer.log" "$NUXT_API_BASE" && curl -s -o "$1-answer.log" "$BASE_URL" && break
    sleep 0.25
  done
  node "$script"
}

port=3000
declare -A looks
for app in $apps; do
  (look "$app" $port $((port + 2100))) > "$app.log" 2>&1 &
  looks[$app]=$!
  port=$((port + 1))
done

failed=0
for app in $apps; do
  wait "${looks[$app]}" || failed=1
  echo "== app $app"
  cat "$app.log"
done
exit $failed
