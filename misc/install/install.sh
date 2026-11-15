#!/bin/sh
# Installs cttt from the GitHub releases of cihandeniz/ctt, or uninstalls it.
#
#   install.sh               the latest release
#   install.sh <version>     release v<version>, e.g. 0.0.0
#   install.sh uninstall     removes it
#
# CTT_INSTALL_DIR picks the folder, ~/.local/bin by default. When the GitHub
# CLI is logged in, it downloads the release, as a private repository needs.
set -eu

REPO=cihandeniz/ctt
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

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

tag=${1:+v$1}
if command -v gh > /dev/null 2>&1 && gh auth status > /dev/null 2>&1; then
  # shellcheck disable=SC2086 # no tag, the latest release
  gh release download $tag -R "$REPO" -D "$tmp" -p "cttt-*-$platform.tar.gz" -p SHA256SUMS
else
  if [ -z "$tag" ]; then
    tag=$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" |
      sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p') || true
    [ -n "$tag" ] || fail "no release found; while the repository is private, log in with 'gh auth login'"
  fi
  archive=cttt-${tag#v}-$platform.tar.gz
  base=https://github.com/$REPO/releases/download/$tag
  curl -fsSL -o "$tmp/$archive" "$base/$archive" || fail "no $archive in release $tag"
  curl -fsSL -o "$tmp/SHA256SUMS" "$base/SHA256SUMS" || fail "no SHA256SUMS in release $tag"
fi

cd "$tmp"
archive=$(ls cttt-*-"$platform".tar.gz)
if command -v sha256sum > /dev/null 2>&1; then
  sum=sha256sum
else
  sum="shasum -a 256"
fi
grep " $archive\$" SHA256SUMS | $sum -c > /dev/null 2>&1 || fail "$archive doesn't match SHA256SUMS"

tar -xzf "$archive" cttt
mkdir -p "$DIR"
mv cttt "$DIR/cttt"
echo "installed $DIR/cttt, ${archive%.tar.gz}"
case ":$PATH:" in
  *":$DIR:"*) ;;
  *) echo "add $DIR to PATH to run cttt" ;;
esac
