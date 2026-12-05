# Agenthub

Agenthub lets you run an AI assistant on your own Docker or Proxmox host. It uses OpenChamber and OpenCode V2. The web interface listens on loopback and requires a password.

## Why do I need OpenRouter?

The hub runs on your machine; the AI models it uses run on providers’ servers. OpenRouter connects your hub to those providers through one account. Leave the model picker on **Auto** and Agenthub chooses a model for each task.

- **What leaves my machine?** The prompt and any context included in a model request, such as file contents or command output, go through OpenRouter to the provider serving that request.
- **What does it cost?** Paid model requests are billed to your OpenRouter account. The cost depends on the model and how much it reads and generates. You can [review model prices](https://openrouter.ai/models) before you start.
- **How do I connect my account?** Sign in to OpenRouter and [create an API key](https://openrouter.ai/keys). This key lets Agenthub make requests on your account. Keep it private and enter it when the installer asks. You’ll use a separate password to sign in to Agenthub.

## Start

Clone this repository and run one of the following from its root.

**Docker** (Linux host with Docker Engine and the Compose v2 plugin):

```bash
./setup.sh docker
```

**Proxmox** (unprivileged Debian 13 LXC, 4 vCPUs, 4 GB RAM, 24 GB disk as a starting point; enable nesting and `/dev/net/tun` if you want Tailscale in the container). Clone the repository inside the container, not on the host, then run:

```bash
sudo ./setup.sh pve
```

The installer asks for the OpenRouter key without echoing it and generates a UI password once. Read the password locally from `secrets/ui-password` (Docker) or `/etc/agenthub/ui-password` (native, root only).

Open `http://127.0.0.1:3000/` on the host, sign in, and select **Auto** in the model picker.

## Models

All routes use OpenRouter. The classifier uses OpenRouter too. The safety net and cache preservation are on.

| Route | Model | Effort |
| --- | --- | --- |
| Trivial | `deepseek/deepseek-v4.1-flash` | default |
| Research | `openai/gpt-6.2-sol` | low |
| Implementation | `openai/gpt-6.2-sol` | medium |
| Hard | `openai/gpt-6.2-sol` | high |
| Low-confidence fallback | `anthropic/claude-haiku-5.5` | low |

These defaults weigh cost per completed task above token price. Verbose cheap models often cost more per task than their list price suggests, based on Artificial Analysis cost-per-task figures. Availability and prices change. Check OpenRouter before you override them.

Edit `config/routing.json` before the first setup, or use OpenChamber's Auto Routing settings on a running installation. Re-running setup keeps the live routing file, UI settings, workspace and credentials.

## Remote access over Tailscale

Keep the hub on loopback and publish it only inside your tailnet. Do not use Funnel.

1. Install Tailscale on the host and sign in: `sudo tailscale up --ssh`.
2. In the Tailscale admin console, enable **MagicDNS** and **HTTPS Certificates**.
3. Publish the local port to your tailnet:

   ```bash
   sudo tailscale serve --bg 3000
   tailscale serve status
   ```

4. On other tailnet devices, open the `https://<hostname>.<tailnet>.ts.net` address that `serve status` prints.

Traffic stays inside the tailnet. A UI password is still required.

## iPhone and iPad

OpenChamber ships a native iOS beta in TestFlight. Join it here: <https://testflight.apple.com/join/5ek6GU1E>.

Two ways to connect the app:

- **Anywhere (Private Relay):** on the host, open **Settings → Remote Instances → Connect to this server**, choose **Add a device**, pick **Anywhere** and create the QR code. In the app, tap **Scan QR code**. Each QR code works once and each device gets its own revocable token. No tailnet is needed.
- **Home network:** same steps, but pick **Home network only**.

If you prefer no TestFlight, add the web app to your home screen: open the tailnet address in Safari, then choose **Share → Add to Home Screen**. The Tailscale app must be connected on the phone.

Known issue: an older TestFlight build reported session creation failures against OpenChamber 2.0 servers. Update the app and the host before you pair, and check [openchamber/openchamber issues](https://github.com/openchamber/openchamber/issues) if it still fails.

## Operations

- **Docker:** `docker compose ps` and `docker compose logs agenthub`. Back up the `agenthub-home` volume and the local `secrets/` directory separately.
- **Native:** `systemctl status agenthub` and `journalctl -u agenthub`. Back up `/var/lib/agenthub` and `/etc/agenthub` separately. After upgrading pinned binaries or changing credentials, restart `agenthub.service` from an external shell when no session is running.
- **First check:** Sign in, send a short request with **Auto** selected, and confirm the routed model in the session.

The starter ships no smart-home access, Git credentials or other personal integrations. Add integrations explicitly for your own environment.

## Security

See [SECURITY.md](SECURITY.md) for reporting and automated updates. The license is MIT, see [LICENSE](LICENSE).
