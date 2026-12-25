#!/bin/bash
# app.sh check              checks the types
# app.sh build              builds the app
# app.sh serve              builds and serves the app and its API, until Ctrl+C
#
# PORT and API_PORT say where, 3000 and 5100 unless set. The API starts with the
# same sample data each time.
set -euo pipefail
cd "$(dirname "$0")"

tools=$PWD
until [ -x "$tools/.node/bin/node" ] || [ "$tools" = / ]; do tools=$(dirname "$tools"); done
export PATH="$tools/.node/bin:$PATH" NUXT_TELEMETRY_DISABLED=1
export HOST=localhost PORT="${PORT:-3000}" API_PORT="${API_PORT:-5100}"
export NUXT_API_BASE="http://localhost:$API_PORT"

serve() {
  npm run build
  trap 'kill $(jobs -p) 2> /dev/null; wait' EXIT
  dotnet api/CallCenter.dll --urls "$NUXT_API_BASE" > api.log 2>&1 &
}

case "${1:-}" in
  check | build)
    npm run "$1"
    ;;
  serve)
    serve
    echo "== app: http://localhost:$PORT, its API: $NUXT_API_BASE"
    npm start
    ;;
  *)
    echo "usage: app.sh check | build | serve" >&2
    exit 2
    ;;
esac
