#!/bin/bash
# begin.sh <run> sets up .work/<run>: a copy of each starting folder, each a git
# repository of its own. The camps' are a and b, by chance, so no path names one;
# .record/camps.json says which is which.
set -euo pipefail
cd "$(dirname "$0")"

[ -n "${1:-}" ] || { echo "usage: begin.sh <run>" >&2; exit 2; }
run=".work/$1"
[ ! -e "$run" ] || { echo "$run is there already" >&2; exit 1; }

camps=(purist rulist)
[ $((RANDOM % 2)) = 0 ] || camps=(rulist purist)

mkdir -p "$run/.record"
cp -r start/backend "$run/backend"
cp -r start/product "$run/product"
cp -r "start/${camps[0]}" "$run/a"
cp -r "start/${camps[1]}" "$run/b"
rm -rf "$run"/{backend,product,a,b}/{bin,obj,api,node_modules,.dotnet,.nuxt,.output,.claude,*.log}
printf '{ "a": "%s", "b": "%s" }\n' "${camps[@]}" > "$run/.record/camps.json"

./deliver.sh "$run"
for part in backend product a b; do
  git -C "$run/$part" init -q -b main
  git -C "$run/$part" add -A
  git -C "$run/$part" -c user.name=dev -c user.email=dev@localhost commit -q -m "The start"
done
./hand-over.sh "$1" a
./hand-over.sh "$1" b
echo "== $run"
