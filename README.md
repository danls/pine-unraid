# Pine on Unraid

Unofficial Linux/amd64 container for [pmndre/pine](https://github.com/pmndre/pine). This runs a new, independent Pine daemon, not a copy of your desktop installation.

## Install

Once the GHCR image is public, use **Docker → Add Container** in Unraid. Set Name to `pine`, Repository to `ghcr.io/danls/pine-unraid:latest`, Network to `bridge`, and leave Privileged off. Add one read/write path from `/mnt/user/appdata/pine` to `/root/.pine`. In Advanced View set Extra Parameters to `--shm-size=1g`. Apply, then enable Autostart on the Docker page.

Alternatively, save [pine.xml](pine.xml) as `/boot/config/plugins/dockerMan/templates-user/my-pine.xml` on the Unraid flash drive, then select `pine` under user templates in **Add Container**. Review the paths before applying.

First startup needs internet access for Chromium. Check the container logs and wait for healthy status. Open **Docker → pine → Console**, enter `pine`, and follow the model setup prompts. For a ChatGPT account you can run `pine login openai-codex` in the console before opening the TUI. Do not paste credentials into issues or logs. The daemon stays running when you disconnect.

## Optional desktop and iOS access over SSH

SSH is off by default. Each authorized device gets **root inside the container**, including access to the same Pine home and mounted data. Use only your own trusted devices. No SSH login to the NAS itself is needed. Use a trusted LAN or VPN; do not expose SSH to the internet or publish the Pine control API.

1. On each Mac use a different Ed25519 key. To create a dedicated one, run `ssh-keygen -t ed25519 -f ~/.ssh/pine_unraid` (never overwrite an existing key), then `ssh-add --apple-use-keychain ~/.ssh/pine_unraid`. Copy only the public part with `pbcopy < ~/.ssh/pine_unraid.pub`.
2. On iOS open Pine → Settings → Pair → This device's key and copy the public key. Allow Local Network access.
3. Update the container, then use **Edit → Add another Path, Port, Variable, Label or Device**. Set variable `PINE_SSH_PUBLIC_KEYS` to the full public keys separated by semicolons, e.g. `ssh-ed25519 AAA… laptop;ssh-ed25519 AAA… desktop;ssh-ed25519 AAA… phone`. No quotes. Never use private keys. Add a TCP port mapping from host 2222 (or another free port) to container 2222. Apply. Find the SHA256 host fingerprint in the container logs and verify it on every device before trusting. The server identity persists in appdata.
4. On each Mac add this block to `~/.ssh/config`, replacing the example IP and host port:

```sshconfig
Host pine-unraid
    HostName 192.168.1.20
    User root
    Port 2222
    IdentityFile ~/.ssh/pine_unraid
    IdentitiesOnly yes
    AddKeysToAgent yes
    UseKeychain yes
```

5. Run `ssh pine-unraid 'command -v pine'` on the Mac, verify the fingerprint, then confirm `ssh -o BatchMode=yes pine-unraid 'command -v pine'` works without a password prompt. In Pine desktop choose **Settings → Pair → Computer** and enter `pine-unraid`. Switch to that computer in the sidebar.
6. On iOS choose **Settings → Pair → SSH** and enter `root@192.168.1.20:2222` with your server address and host port. Compare the fingerprint and select the server. Your Mac can be off.

Remove one key and Apply to revoke that device, or clear the variable and remove the port mapping to disable SSH. The tunnel allows local TCP forwarding to Pine's default loopback port 7463. Keep that default. These are shared owner sessions, not independent user accounts.

## Isolation

No host ports, Docker socket, host network or privileged mode are needed. The loopback health API is not a web UI. The image runs as container root. Treat every writable mount as accessible to agents. Protect appdata from network shares and back it up securely. Mount additional directories read-only where possible. Without extra sandbox rights, safe agents and external event runs lack shell access; command sources, ACP, worktrees and folder undo may be unavailable.

## Updates and recovery

GitHub Actions checks npm's `latest` and `next` tags every six hours, and rebuilds on pushes to main or manual dispatch. It tests each channel independently with an empty volume and again after container recreation before pushing. A scheduled check skips unchanged Pine versions. Manually dispatch for base image refreshes. GitHub may disable schedules after 60 days without repository activity on a public repo.

Use Unraid's Check for Updates and Update buttons for `:latest`, or opt into `:next` for previews. Version tags such as `:0.110.0` select a Pine release, not an immutable OS build. Record the image digest for exact rollbacks. Stop the container and back up appdata before upgrading. To revert, restore the matching backup and select the previous image digest. Don't use `pine update` inside the container: container recreation discards changes outside the mount.

## Maintainers

Allow Actions to write packages. After the first successful push, check the GHCR package visibility; new packages are typically private even for public repos. To allow anonymous pulls, set the package to public in GitHub package settings. Forks must also change the repository references in the Dockerfile and XML.

Local test: build with `docker build --platform linux/amd64 --build-arg PINE_VERSION=0.110.0 -t pine-unraid:test .` and run `bash smoke.sh pine-unraid:test`. The test creates and removes its own disposable Docker volume.
