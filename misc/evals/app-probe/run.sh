#!/bin/bash
# run.sh purist|rulist runs a camp's starting app with the API, until Ctrl+C.
set -euo pipefail
cd "$(dirname "$0")"

case "${1:-}" in
  purist) export PORT=3001 API_PORT=5101 ;;
  rulist) export PORT=3002 API_PORT=5102 ;;
  *) echo "usage: run.sh purist|rulist" >&2; exit 2 ;;
esac

# the cttt make run just built, for who has none installed
export PATH="$PATH:$PWD/../../../tool/bin"

./deliver.sh start
exec "start/$1/app.sh" serve
