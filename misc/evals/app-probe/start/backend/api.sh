#!/bin/bash
# api.sh build             builds the API and writes openapi.json
# api.sh try <script.sh>   builds and serves it, runs a script on it, stops
#
# API_PORT says where, 5100 unless set. A script reads the address from BASE_URL.
set -euo pipefail
cd "$(dirname "$0")"

tools=$PWD
until [ -d "$tools/.packages" ] || [ "$tools" = / ]; do tools=$(dirname "$tools"); done
export DOTNET_CLI_HOME="$PWD/.dotnet" DOTNET_NOLOGO=1 DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_CLI_WORKLOAD_UPDATE_NOTIFY_DISABLE=1
export BASE_URL="http://localhost:${API_PORT:-5100}"

# clean, as a build stops at files another user built; from the packages at
# hand, so it needs no internet
build() {
  rm -rf bin obj
  dotnet build -v quiet -p:RestoreSources="$tools/.packages"
}

case "${1:-}" in
  build)
    build
    ;;
  try)
    [ -f "${2:-}" ] || { echo "usage: api.sh try <script.sh>" >&2; exit 2; }
    build
    trap 'kill $(jobs -p) 2> /dev/null' EXIT
    dotnet bin/Debug/net10.0/CallCenter.dll --urls "$BASE_URL" > api.log 2>&1 &
    for _ in $(seq 60); do
      curl -s -o answer.log "$BASE_URL" && break
      sleep 0.25
    done
    bash "$2"
    ;;
  *)
    echo "usage: api.sh build | try <script.sh>" >&2
    exit 2
    ;;
esac
