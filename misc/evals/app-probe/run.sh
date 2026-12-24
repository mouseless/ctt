#!/bin/bash
# run.sh purist|rulist runs a camp's app with the API, until Ctrl+C: as the camp
# last handed it over in the latest run, else its starting app.
set -euo pipefail
cd "$(dirname "$0")"

case "${1:-}" in
  purist) export PORT=3001 API_PORT=5101 ;;
  rulist) export PORT=3002 API_PORT=5102 ;;
  *) echo "usage: run.sh purist|rulist" >&2; exit 2 ;;
esac

# the cttt make run just built, for who has none installed
export PATH="$PWD/.node/bin:$PATH:$PWD/../../../tool/bin"

run=$(ls -td .work/*/ 2> /dev/null | head -1 || true)
if [ -z "$run" ]; then
  ./deliver.sh start
  exec "start/$1/app.sh" serve
fi

camp=$(node -p "const c = JSON.parse(fs.readFileSync('$run.record/camps.json')); Object.keys(c).find(k => c[k] === '$1')")
export HOST=localhost NUXT_API_BASE="http://localhost:$API_PORT"

trap 'kill $(jobs -p) 2> /dev/null' EXIT
echo "== the $1's app in $run$camp: http://localhost:$PORT, its API: $NUXT_API_BASE"
dotnet "${run}product/$camp/api/CallCenter.dll" --urls "$NUXT_API_BASE" --Logging:LogLevel:Default=Warning &
node "${run}product/$camp/app/server/index.mjs"
