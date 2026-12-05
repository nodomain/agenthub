# Agent Hub Starter

Self-host OpenChamber and OpenCode V2 with OpenRouter model routing. The starter supports Docker Compose and a native Debian 13 Proxmox LXC. It starts on loopback and requires a UI password. Bring your own [OpenRouter key](https://openrouter.ai/keys).

## Start

Clone this repository and run one of the following from its root.

**Docker:** On a Linux host with Docker Engine and the Compose v2 plugin:

```bash
./setup.sh docker
```

**Proxmox:** Create an unprivileged Debian 13 LXC (4 vCPUs, 4 GB RAM and 24 GB disk are a starting point). Install Git and clone the repository **inside** the container, then run:

```bash
sudo ./setup.sh pve
```

The installer prompts for the API key without echoing it and generates a UI password once. Read the password locally from `secrets/ui-password` (Docker) or `/etc/agenthub/ui-password` (native, root only). Open `http://127.0.0.1:3000/`, sign in, and select **Auto** in the model picker. For a remote host, use an SSH forward to port 3000 on the Docker host or LXC, or configure Tailscale Serve on that machine. The starter does not publish the UI to the internet.

## Models

All routes use OpenRouter. The built-in classifier is configured to use OpenRouter. The safety net and cache preservation are enabled.

| Route | Model | Effort |
| --- | --- | --- |
| Trivial | `deepseek/deepseek-v4.1-flash` | Default |
| Research | `openai/gpt-6.2-sol` | Low |
| Implementation | `openai/gpt-6.2-sol` | Medium |
| Hard | `openai/gpt-6.2-sol` | High |
| Low-confidence fallback | `anthropic/claude-haiku-5.5` | Low |

These defaults balance cost per completed task with stronger reasoning for complex work. Availability and prices can change; check OpenRouter before overriding them. Edit `config/routing.json` before first setup or use OpenChamber's Auto Routing settings on a running installation. Re-running setup preserves the live routing file, UI settings, workspace and credentials.

## Operations

- **Docker:** `docker compose ps` and `docker compose logs agenthub`. Back up the `agenthub-home` volume and the local `secrets/` directory separately. The container starts as root only to read the bind-mounted secrets, then drops privileges before launching OpenChamber.
- **Native:** `systemctl status agenthub` and `journalctl -u agenthub`. Back up `/var/lib/agenthub` and `/etc/agenthub` separately. After upgrading pinned binaries or changing credentials, restart `agenthub.service` from an external shell when sessions are idle.
- **First check:** Confirm the UI asks for its password, then send a short request with **Auto** selected and check the routed model. A billing-enabled key may be needed for the classifier and models.

The starter ships no smart-home access, Git credentials, or other personal integrations. Add integrations explicitly for your own environment.
