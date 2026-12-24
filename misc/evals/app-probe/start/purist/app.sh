#!/bin/bash
# app.sh check              checks the types
# app.sh build              builds the app
# app.sh serve              builds and serves the app and its API, until Ctrl+C
# app.sh try <script.mjs>   serves both, runs a Playwright script on them, stops
#
# PORT and API_PORT say where, 3000 and 5100 unless set. A script reads the
# app's address from BASE_URL. The API starts with the same sample data each time.
set -euo pipefail
cd "$(dirname "$0")"

tools=$PWD
until [ -x "$tools/.node/bin/node" ] || [ "$tools" = / ]; do tools=$(dirname "$tools"); done
export PATH="$tools/.node/bin:$PATH" NUXT_TELEMETRY_DISABLED=1 PLAYWRIGHT_BROWSERS_PATH=0
export HOST=localhost PORT="${PORT:-3000}" API_PORT="${API_PORT:-5100}"
export BASE_URL="http://localhost:$PORT" NUXT_API_BASE="http://localhost:$API_PORT"

serve() {
  npm run build
  trap 'kill $(jobs -p) 2> /dev/null' EXIT
  dotnet api/CallCenter.dll --urls "$NUXT_API_BASE" > api.log 2>&1 &
}

case "${1:-}" in
  check | build)
    npm run "$1"
    ;;
  serve)
    serve
    echo "== app: $BASE_URL, its API: $NUXT_API_BASE"
    npm start
    ;;
  try)
    [ -f "${2:-}" ] || { echo "usage: app.sh try <script.mjs>" >&2; exit 2; }
    serve > build.log 2>&1 || { cat build.log >&2; exit 1; }
    npm start > app.log 2>&1 &
    for _ in $(seq 60); do
      curl -s -o answer.log "$NUXT_API_BASE" && curl -s -o answer.log "$BASE_URL" && break
      sleep 0.25
    done
    node "$2"
    ;;
  *)
    echo "usage: app.sh check | build | serve | try <script.mjs>" >&2
    exit 2
    ;;
esac
