#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=versions.env
source "$root/versions.env"
install_dir=${AGENTHUB_INSTALL_DIR:-/opt/agenthub}
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
cd "$scratch"

case $(uname -m) in
  x86_64) arch=x64 ;;
  aarch64) arch=arm64 ;;
  *) echo 'Only x86_64 and aarch64 are supported.' >&2; exit 1 ;;
esac

node_dir="$install_dir/node-$NODE_VERSION"
if [[ ! -x "$node_dir/bin/node" ]]; then
  archive="node-v${NODE_VERSION}-linux-${arch}.tar.xz"
  release="https://nodejs.org/dist/v${NODE_VERSION}"
  curl -fsSLO "$release/$archive"
  curl -fsSL "$release/SHASUMS256.txt" | grep -F "  $archive" > checksum
  sha256sum -c checksum
  tar -xJf "$archive"
  install -d "$install_dir"
  mv "${archive%.tar.xz}" "$node_dir"
fi
export PATH="$node_dir/bin:$PATH"

if [[ ! -x "$install_dir/bin/opencode" ]] || [[ $("$install_dir/bin/opencode" --version) != "v$OPENCODE_VERSION" ]]; then
  mkdir "$scratch/home"
  curl -fsSL https://opencode.ai/v2/install -o opencode-install.sh
  HOME="$scratch/home" bash opencode-install.sh --version "$OPENCODE_VERSION" --no-modify-path
  install -D -m 0755 "$scratch/home/.opencode/bin/opencode" "$install_dir/bin/opencode"
fi

web_dir="$install_dir/web-$OPENCHAMBER_VERSION"
if [[ ! -x "$web_dir/bin/openchamber" ]]; then
  npm install --global --prefix "$web_dir" --no-audit --no-fund "@openchamber/web@$OPENCHAMBER_VERSION"
fi
ln -sfn "$node_dir" "$install_dir/node"
ln -sfn "$web_dir" "$install_dir/web"
install -D -m 0755 "$root/scripts/start.sh" "$install_dir/start.sh"
install -D -m 0644 "$root/config/routing.json" "$install_dir/routing.json"
