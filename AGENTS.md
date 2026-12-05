# AGENTS.md

Guidance for AI agents and humans working on this repository.

## Layout

- `setup.sh docker | sudo ./setup.sh pve`: one entry point per deployment path.
- `scripts/install-tools.sh`: pins and installs Node, OpenCode V2 and OpenChamber from `versions.env`.
- `scripts/start.sh`: runs OpenChamber as an unprivileged user; seeds routing only when missing.
- `config/routing.json`: model routing defaults. `config/agenthub.service`: systemd unit for native installs.
- `.github/`: CI, Dependabot and the auto-merge workflow.

## Rules

- Keep both deployment paths on `scripts/start.sh`, `config/routing.json` and `versions.env`. Re-running setup must keep existing settings and credentials.
- Choose models by cost per completed task, not token price. Check availability, tool support and effort variants before changing defaults.
- Never commit personal hostnames, tailnet names, IP addresses, credentials or external integrations.
- Run OpenChamber without root. Keep the UI on loopback and password-protected. Publish only through Tailscale Serve, never Funnel.
- Do not restart the hub from a session that the hub hosts. Restart from an external shell when no session is running.
- Before pushing: `shellcheck -x setup.sh scripts/*.sh`, the JSON checks in CI, and a clean start with a repeated run where the runtime is available.
- Work on a feature branch, open a pull request and squash-merge it once CI passes. Enable auto-merge only when the repository allows it.
- Dependabot patch and minor updates merge automatically after CI. Review major updates by hand.
