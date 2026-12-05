#!/usr/bin/env bash
set -euo pipefail
umask 077
cd -- "$(dirname -- "$0")"

case ${1:-} in
  docker)
    docker compose version >/dev/null
    secret_dir=secrets
    ;;
  pve)
    [[ $EUID == 0 ]] || { echo 'Run sudo ./setup.sh pve inside the guest.' >&2; exit 1; }
    [[ -d /run/systemd/system ]] || { echo 'The guest must run systemd.' >&2; exit 1; }
    secret_dir=/etc/agenthub
    ;;
  *) echo 'Usage: ./setup.sh docker | sudo ./setup.sh pve' >&2; exit 2 ;;
esac

install -d -m 0700 "$secret_dir"
if [[ ! -s "$secret_dir/openrouter-key" ]]; then
  echo 'Agenthub sends model requests through your OpenRouter account. Paid requests are billed to that account.' >&2
  echo 'Create your private API key at https://openrouter.ai/keys' >&2
  read -r -s -p 'OpenRouter API key: ' key
  echo
  [[ -n "$key" ]] || { echo 'An OpenRouter key is required.' >&2; exit 1; }
  printf '%s\n' "$key" > "$secret_dir/openrouter-key"
  unset key
fi
if [[ ! -s "$secret_dir/ui-password" ]]; then
  od -An -N24 -tx1 /dev/urandom | tr -d ' \n' > "$secret_dir/ui-password"
fi
chmod 0600 "$secret_dir/openrouter-key" "$secret_dir/ui-password"

if [[ $1 == docker ]]; then
  docker compose up -d --build --wait
else
  apt-get update
  apt-get install -y --no-install-recommends ca-certificates curl git openssh-client xz-utils
  if ! id agenthub >/dev/null 2>&1; then
    useradd --system --user-group --home-dir /var/lib/agenthub --shell /usr/sbin/nologin agenthub
  fi
  bash scripts/install-tools.sh
  install -m 0644 config/agenthub.service /etc/systemd/system/agenthub.service
  systemctl daemon-reload
  systemctl enable --now agenthub.service
  curl --fail --silent --show-error --retry 25 --retry-connrefused --retry-delay 1 \
    --max-time 5 http://127.0.0.1:3000/ -o /dev/null
fi

printf 'Agent Hub: http://127.0.0.1:3000/\nUI password file: %s/ui-password\n' "$secret_dir"
