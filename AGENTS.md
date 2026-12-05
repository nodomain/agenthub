# Agent Hub Starter

- `setup.sh docker` runs Docker Compose; `setup.sh pve` provisions a Debian 13 guest using systemd. Run the native setup inside the guest, never on the Proxmox host.
- Keep both deployment paths using `scripts/start.sh`, `config/routing.json`, and `versions.env`. New installs get the checked-in routing defaults; existing settings and credentials must survive re-runs.
- Model cost per completed task matters more than token price alone. Check model availability, tool support, and effort variants before changing defaults.
- Keep personal hostnames, addresses, credentials, and external integrations out of the repository. Run OpenChamber without root privileges. Keep the published UI on loopback and password-protected.
- Do not restart the hub from a session hosted by that hub. Schedule restarts from the host shell when sessions are idle.
- Before pushing, check shell syntax, JSON, and a clean startup and repeat run where the runtime is available. Use feature branches and PRs with auto-merge when supported.
