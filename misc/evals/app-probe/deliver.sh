#!/bin/bash
# deliver.sh <folder> builds the API in <folder>/backend, and gives it with its
# OpenAPI file to each camp beside it: start, or a run's folder.
set -euo pipefail
cd "$(dirname "$0")"

[ -x .node/bin/node ] && [ -d node_modules ] || { echo "run misc/evals/app-probe/setup.sh first" >&2; exit 1; }

"$1/backend/api.sh" build
for app in "$1"/*/app.sh; do
  camp=$(dirname "$app")
  mkdir -p "$camp/api"
  # never written in place, as a running API may hold them
  cp -r --remove-destination "$1"/backend/bin/Debug/net10.0/. "$camp/api/"
  cp "$1/backend/openapi.json" "$camp/openapi.json"
done
