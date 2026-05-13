# Hermes Gateway Host

This directory manages a Hetzner-hosted Hermes gateway.

- `infra/`: OpenTofu-managed Hetzner server, SSH key, and firewall.
- `nixos/`: NixOS flake for the Hermes gateway service.
- `secrets/hermes.env.bin`: sops-encrypted sanitized dotenv copy of `.hermes/.env`.
- `secrets/age/hermes-host-key.txt`: local age identity used by the host, ignored by git.

Deploy:

```sh
./scripts/deploy.sh
```

The server starts from Ubuntu 24.04 only long enough for `nixos-infect` to convert it to NixOS. After SSH returns on NixOS, the script uploads `/etc/nixos`, installs the age key for sops-nix, runs `nixos-rebuild switch --flake /etc/nixos#hermes`, and verifies `hermes-agent` is active.
