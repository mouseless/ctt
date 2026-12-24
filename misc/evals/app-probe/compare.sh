#!/bin/bash
# Runs both starting apps and compares them step by step: compare.mjs.
set -euo pipefail
cd "$(dirname "$0")"

trap 'kill $(jobs -p) 2> /dev/null' EXIT
for camp in "purist 3001" "rulist 3002"; do
  read -r name port <<< "$camp"
  ./run.sh "$name" > ".$name.log" 2>&1 &
  for _ in $(seq 240); do
    curl -sf -o .answer "http://localhost:$port/api/tickets" && break
    kill -0 $! 2> /dev/null || { cat ".$name.log" >&2; exit 1; }
    sleep 0.25
  done
done
rm -f .answer

PLAYWRIGHT_BROWSERS_PATH=0 .node/bin/node compare.mjs
