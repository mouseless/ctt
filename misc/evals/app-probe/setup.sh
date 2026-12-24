#!/bin/bash
# Installs all the probe needs inside this folder: Node 24, the npm packages,
# Playwright's browser and the backend's .NET packages. Safe to run again.
set -euo pipefail
cd "$(dirname "$0")"

base=https://nodejs.org/dist/latest-v24.x
case "$(uname -m)" in
  aarch64 | arm64) arch=arm64 ;;
  x86_64) arch=x64 ;;
  *) echo "no Node build known for $(uname -m)" >&2; exit 1 ;;
esac

if [ ! -x .node/bin/node ]; then
  mkdir -p .node
  sums=$(curl -fsSL --max-time 60 "$base/SHASUMS256.txt")
  line=$(grep "linux-$arch.tar.xz\$" <<< "$sums")
  archive=${line##* }
  curl -fsSL --max-time 300 -o ".node/$archive" "$base/$archive"
  (cd .node && sha256sum -c - <<< "$line" && tar -xJf "$archive" --strip-components=1 && rm "$archive")
fi

export PATH="$PWD/.node/bin:$PATH"
export npm_config_cache="$PWD/.node/npm-cache"
export PLAYWRIGHT_BROWSERS_PATH=0
export DOTNET_CLI_HOME="$PWD/.node/dotnet" DOTNET_NOLOGO=1 DOTNET_CLI_TELEMETRY_OPTOUT=1 NUXT_TELEMETRY_DISABLED=1

echo "== node $(node --version)"
echo "== npm packages"
npm install --no-fund --no-audit
echo "== Playwright's browser"
npx playwright install chromium
echo "== .NET packages"
dotnet restore start/backend
echo "== done"
