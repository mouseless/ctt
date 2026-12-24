#!/bin/bash
# hand-over.sh <run> a|b builds a camp's app and gives it to the product owner.
set -euo pipefail
cd "$(dirname "$0")/.work/$1"

"$2/app.sh" build > "$2/build.log" 2>&1 || { cat "$2/build.log" >&2; exit 1; }
rm -rf "product/$2"
mkdir -p "product/$2"
cp -r "$2/.output" "product/$2/app"
cp -r "$2/api" "product/$2/api"
