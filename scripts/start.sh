#!/usr/bin/env bash
set -euo pipefail
umask 077

install_dir=$(cd -- "$(dirname -- "$0")" && pwd)
export PATH="$install_dir/bin:$install_dir/node/bin:$install_dir/web/bin:$PATH"
secret_dir=${CREDENTIALS_DIRECTORY:-/run/agenthub-secrets}
OPENROUTER_API_KEY=${OPENROUTER_API_KEY:-$(cat "$secret_dir/openrouter-key")}
OPENCHAMBER_UI_PASSWORD=${OPENCHAMBER_UI_PASSWORD:-$(cat "$secret_dir/ui-password")}
: "${OPENROUTER_API_KEY:?OpenRouter key is empty}"
: "${OPENCHAMBER_UI_PASSWORD:?UI password is empty}"
export OPENROUTER_API_KEY OPENCHAMBER_UI_PASSWORD

if [[ $EUID == 0 ]]; then
  exec setpriv --reuid=10001 --regid=10001 --clear-groups --no-new-privs "$0"
fi

export OPENCHAMBER_DATA_DIR="$HOME/.config/openchamber"
mkdir -p "$OPENCHAMBER_DATA_DIR" "$HOME/workspace"
seed() {
  local target=$1 tmp
  tmp=$(mktemp "$OPENCHAMBER_DATA_DIR/.seed.XXXXXX")
  cat > "$tmp"
  if [[ ! -e "$target" ]]; then
    ln "$tmp" "$target" || test -e "$target"
  fi
  rm -f "$tmp"
}
seed "$OPENCHAMBER_DATA_DIR/routing.json" < "$install_dir/routing.json"
seed "$OPENCHAMBER_DATA_DIR/classification.json" <<'JSON'
{ "version": 1, "source": "openrouter" }
JSON

cd "$HOME/workspace"
exec openchamber serve --foreground --host "${AGENTHUB_BIND:-127.0.0.1}" --port "${AGENTHUB_PORT:-3000}"
