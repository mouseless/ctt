#!/bin/bash
# run.sh purist|rulist runs a camp's app on the shared API. Ctrl+C stops both.
# The app is built and served, as nuxt dev needs a Unix socket, which an agent's
# sandbox forbids.
set -euo pipefail
cd "$(dirname "$0")"

case "${1:-}" in
  purist) api=5101 app=3001 ;;
  rulist) api=5102 app=3002 ;;
  *) echo "usage: run.sh purist|rulist" >&2; exit 2 ;;
esac

[ -x .node/bin/node ] && [ -d node_modules ] || { echo "run misc/evals/app-probe/setup.sh first" >&2; exit 1; }
[ -f "start/$1/package.json" ] || { echo "the $1's app isn't written yet" >&2; exit 1; }

# the cttt make run just built, for who has none installed
export PATH="$PWD/.node/bin:$PATH:$PWD/../../../tool/bin" NUXT_TELEMETRY_DISABLED=1
export DOTNET_CLI_HOME="$PWD/.node/dotnet" DOTNET_NOLOGO=1 DOTNET_CLI_TELEMETRY_OPTOUT=1

dotnet build start/backend --no-restore -v quiet
cp start/backend/openapi.json "start/$1/openapi.json"
npm --prefix "start/$1" run build
dotnet start/backend/bin/Debug/net10.0/CallCenter.dll --urls "http://localhost:$api" &
trap 'kill $!' EXIT
echo "== $1: http://localhost:$app, its API: http://localhost:$api"
HOST=localhost PORT="$app" NUXT_API_BASE="http://localhost:$api" npm --prefix "start/$1" start
