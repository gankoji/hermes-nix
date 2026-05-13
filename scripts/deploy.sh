#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -f .hermes/.env ]]; then
  echo "Missing .hermes/.env" >&2
  exit 1
fi

set -a
# shellcheck disable=SC1091
. .hermes/.env
set +a

: "${HETZNER_TOKEN:?HETZNER_TOKEN is required in .hermes/.env}"
export TF_VAR_hcloud_token="$HETZNER_TOKEN"

if [[ ! -f secrets/hermes.env.bin ]]; then
  echo "Missing encrypted secrets/hermes.env.bin" >&2
  exit 1
fi

if [[ ! -f secrets/age/hermes-host-key.txt ]]; then
  echo "Missing secrets/age/hermes-host-key.txt" >&2
  exit 1
fi

tofu -chdir=infra init
tofu -chdir=infra apply -auto-approve

IP="$(tofu -chdir=infra output -raw ipv4_address)"
SSH_OPTS=(
  -o StrictHostKeyChecking=accept-new
  -o UserKnownHostsFile="$HOME/.ssh/known_hosts"
  -o ConnectTimeout=10
)

echo "Waiting for NixOS SSH on $IP..."
ready=false
for _ in $(seq 1 120); do
  if ssh "${SSH_OPTS[@]}" "root@$IP" 'test -e /etc/NIXOS && command -v nixos-rebuild >/dev/null 2>&1' >/dev/null 2>&1; then
    ready=true
    break
  fi
  sleep 10
done

if [[ "$ready" != true ]]; then
  echo "Timed out waiting for NixOS. Try: ssh root@$IP 'tail -100 /root/nixos-infect.log'" >&2
  exit 1
fi

echo "Uploading NixOS configuration and sops material..."
ssh "${SSH_OPTS[@]}" "root@$IP" 'mkdir -p /root/hermes-deploy/secrets /var/lib/sops-nix /etc/nixos/secrets'
scp -q "${SSH_OPTS[@]}" nixos/flake.nix nixos/configuration.nix nixos/hermes-config.yaml nixos/SOUL.md "root@$IP:/root/hermes-deploy/"
scp -q "${SSH_OPTS[@]}" secrets/hermes.env.bin "root@$IP:/root/hermes-deploy/secrets/hermes.env.bin"
scp -q "${SSH_OPTS[@]}" secrets/age/hermes-host-key.txt "root@$IP:/root/hermes-age-key.txt"

ssh "${SSH_OPTS[@]}" "root@$IP" '
  set -euo pipefail
  install -o root -g root -m 0400 /root/hermes-age-key.txt /var/lib/sops-nix/key.txt
  rm -f /root/hermes-age-key.txt
  install -o root -g root -m 0644 /root/hermes-deploy/flake.nix /etc/nixos/flake.nix
  install -o root -g root -m 0644 /root/hermes-deploy/configuration.nix /etc/nixos/configuration.nix
  install -o root -g root -m 0644 /root/hermes-deploy/hermes-config.yaml /etc/nixos/hermes-config.yaml
  install -o root -g root -m 0644 /root/hermes-deploy/SOUL.md /etc/nixos/SOUL.md
  install -o root -g root -m 0600 /root/hermes-deploy/secrets/hermes.env.bin /etc/nixos/secrets/hermes.env.bin
  nix --extra-experimental-features "nix-command flakes" flake lock /etc/nixos
  nixos-rebuild switch --flake /etc/nixos#hermes
  systemctl restart hermes-agent
  systemctl is-active --quiet hermes-agent
'

echo "Hermes host is deployed at $IP"
echo "SSH: ssh root@$IP"
echo "Logs: ssh root@$IP 'journalctl -u hermes-agent -f'"
