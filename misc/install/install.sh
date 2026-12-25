#!/bin/sh
# Installs cttt from the GitHub releases of mouseless/ctt, or uninstalls it.
#
#   install.sh               the latest release
#   install.sh <version>     release v<version>, e.g. 0.0.0
#   install.sh uninstall     removes it
#
# CTT_INSTALL_DIR picks the folder, ~/.local/bin by default.
set -eu

REPO=mouseless/ctt
DIR=${CTT_INSTALL_DIR:-$HOME/.local/bin}

fail() {
  echo "install.sh: $*" >&2
  exit 1
}

if [ "${1:-}" = uninstall ]; then
  if [ -e "$DIR/cttt" ]; then
    rm -f "$DIR/cttt"
    echo "removed $DIR/cttt"
  else
    echo "no cttt in $DIR"
  fi
  exit 0
fi

case $(uname -s) in
  Linux) os=linux ;;
  Darwin) os=macos ;;
  *) fail "no release for $(uname -s); on Windows, run install.ps1" ;;
esac
case $(uname -m) in
  x86_64 | amd64) arch=x86_64 ;;
  aarch64 | arm64) arch=arm64 ;;
  *) fail "no release for $(uname -m)" ;;
esac
platform=$os-$arch

release=latest/download
[ -z "${1:-}" ] || release=download/v$1
url=https://github.com/$REPO/releases/$release

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/SHA256SUMS" "$url/SHA256SUMS" || fail "couldn't download $url/SHA256SUMS"
archive=$(grep -o "cttt-[^ ]*-$platform\.tar\.gz" "$tmp/SHA256SUMS") || fail "the release has no build for $platform"
curl -fsSL -o "$tmp/$archive" "$url/$archive" || fail "couldn't download $url/$archive"

if command -v sha256sum > /dev/null 2>&1; then
  sum=sha256sum
else
  sum="shasum -a 256"
fi
(cd "$tmp" && grep " $archive\$" SHA256SUMS | $sum -c > /dev/null 2>&1) || fail "$archive doesn't match SHA256SUMS"

mkdir -p "$DIR"
tar -xzf "$tmp/$archive" -C "$tmp" cttt
mv "$tmp/cttt" "$DIR/cttt"
echo "installed $DIR/cttt, ${archive%.tar.gz}"
case ":$PATH:" in
  *":$DIR:"*) ;;
  *) echo "add $DIR to PATH to run cttt" ;;
esac
