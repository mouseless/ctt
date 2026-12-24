#!/bin/bash
# Runs both starting apps and compares them step by step: compare.mjs.
set -euo pipefail
cd "$(dirname "$0")"

export PATH="$PATH:$PWD/../../../tool/bin"
./deliver.sh start

trap 'kill $(jobs -p) 2> /dev/null' EXIT
for camp in "purist 3001 5101" "rulist 3002 5102"; do
  read -r name port api_port <<< "$camp"
  PORT=$port API_PORT=$api_port "start/$name/app.sh" serve > ".$name.log" 2>&1 &
  for _ in $(seq 240); do
    curl -sf -o .answer "http://localhost:$port/api/tickets" && break
    kill -0 $! 2> /dev/null || { cat ".$name.log" >&2; exit 1; }
    sleep 0.25
  done
done
rm -f .answer

PLAYWRIGHT_BROWSERS_PATH=0 .node/bin/node compare.mjs
