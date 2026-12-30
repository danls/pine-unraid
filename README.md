<img src="assets/pine.png" width="80" alt="Pine">

# Pine on Unraid

> **Independent community project.** Not affiliated with, sponsored by, or endorsed by Pine, its developers, or Unraid. Provided **as is**, without warranty. Use at your own risk. See the [disclaimer and limitations of liability](DISCLAIMER.md).

Run [Pine](https://github.com/pmndre/pine) on an always-on Unraid server. Connect Macs and iPhones to the same conversations, agents and files. This **unofficial Linux/amd64 package** starts a new Pine home; it does not copy your desktop installation.

[Download template](https://raw.githubusercontent.com/danls/pine-unraid/main/pine.xml) · [macOS](docs/mac.md) · [iOS](docs/ios.md) · [Troubleshooting](docs/help.md) · [Maintenance](docs/maintainers.md)

## Quick start: Tailscale + SSH

Use the container's own Tailscale address. No router forwarding, host SSH login, exposed Docker ports or public web UI required. For console-only use, skip keys and Tailscale.

1. **Collect public keys.** Follow step 1 for [Mac](docs/mac.md) or [iPhone](docs/ios.md). Use a separate Ed25519 key per device. Never copy a private key. Every authorized key grants **root inside the container** and access to the same Pine data. This is for trusted devices, not isolated user accounts.
2. **Install the template.** Save [pine.xml](https://raw.githubusercontent.com/danls/pine-unraid/main/pine.xml) as `/boot/config/plugins/dockerMan/templates-user/my-pine.xml` on Unraid. Choose **Docker → Add Container → User templates → pine**. Already installed? Edit the existing container instead; new template fields may need adding manually.
3. **Check the values below.** Paste complete public keys into `PINE_SSH_PUBLIC_KEYS`, separated by semicolons. Example format: `ssh-ed25519 AAA… laptop;ssh-ed25519 AAA… phone`. Leave empty for SSH off.
4. **Enable Use Tailscale** in the container editor. Choose a unique, non-sensitive hostname. Leave **Tailscale SSH**, **Serve** and **Funnel** off. Use the state directory below under Tailscale advanced settings. Click **Apply**. Open the container log and follow the Tailscale sign-in link privately. Restrict tailnet access to trusted devices on TCP 2222.
5. **Connect.** Wait for healthy status; initial Chromium downloads can take several minutes. Find the container's Tailscale IP in the Tailscale admin console and the SSH fingerprint in Unraid logs. Finish the [Mac](docs/mac.md) or [iOS](docs/ios.md) guide. Enable Autostart on the Docker page.
6. **Choose a model** on the remote machine in Pine, or open the container console and run `pine` for terminal onboarding. For ChatGPT, `pine login openai-codex` is also available in the container. A model is not bundled.

| Setting | Value |
| --- | --- |
| Name / repository | `pine` / `ghcr.io/danls/pine-unraid:latest` |
| Network / privileged | Bridge / off |
| Appdata (read/write) | `/mnt/user/appdata/pine` → `/root/.pine` |
| Tailscale State Directory | `/root/.pine/.tailscale_state` |
| Extra Parameters | `--shm-size=1g` |
| Ports with per-container Tailscale | None mapped; SSH listens inside the container on `2222` when enabled |

**LAN alternative:** Without per-container Tailscale, map a free TCP host port, e.g. `2223`, to `2222` in the container. Use the NAS LAN address and host port in the client guides. Only do this on a trusted LAN. Do not publish port `7463` or forward SSH through your router.

## Updates and privacy

- Use **Docker → Check for Updates → Update**. Back up appdata with Pine stopped first. Record the old image digest; restore that digest and matching backup for rollback. Don't use `pine update` inside the container. Preview builds use `:next` when published.
- Keep appdata private: it holds credentials, workspaces, SSH host identity and Tailscale state. Avoid the Docker socket and unnecessary mounts. Prefer read-only data shares. Remove a device's public key and Apply to revoke its login.
- Tailscale is independent of [Pine's peer signaling](docs/help.md#peer-signaling). SSH access does not require a WebRTC invite.

[Unraid Tailscale documentation](https://docs.unraid.net/unraid-os/system-administration/secure-your-server/tailscale/) · [Report a packaging issue](https://github.com/danls/pine-unraid/issues)

The [official Pine desktop icon](https://github.com/pmndre/pine/blob/d3bd3fe390b733243b575ccbca2b3d384fa46fe3/desktop/assets/icon.png) is reproduced unchanged under the [upstream MIT license](assets/LICENSE.pine). This project is not endorsed by Pine or Unraid.
