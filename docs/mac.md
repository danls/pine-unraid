# Connect Pine for macOS

### 1. Prepare this Mac

Use a different key on every Mac. If you already have a dedicated Ed25519 key, use its path below instead. Never overwrite an existing key. Choose a passphrase when prompted.

```sh
mkdir -p ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/pine_unraid -C 'pine-laptop'
ssh-add --apple-use-keychain ~/.ssh/pine_unraid
pbcopy < ~/.ssh/pine_unraid.pub
```

Paste the public line into the [Unraid setup](../README.md#quick-start-tailscale--ssh). Keep other keys, separated by semicolons. Start Tailscale on the Mac.

### 2. Add a stable SSH alias

In `~/.ssh/config`, add this block before broad `Host *` defaults. Replace `100.100.100.20` with the **container's** Tailscale IP. If you chose LAN access use the NAS address and mapped host port instead. Do not duplicate an existing alias.

```sshconfig
Host pine-unraid
    HostName 100.100.100.20
    User root
    Port 2222
    IdentityFile ~/.ssh/pine_unraid
    IdentitiesOnly yes
    AddKeysToAgent yes
    UseKeychain yes
```

### 3. Verify and connect

Run `ssh pine-unraid 'command -v pine'`. Compare the SHA256 fingerprint to **Unraid → Docker → pine → Logs** before accepting. If it differs, stop. Then run `ssh -o BatchMode=yes pine-unraid 'command -v pine'`. Both should print `/usr/local/bin/pine`; the second must work without a prompt.

In Pine choose **Settings → Pair → Computer**, enter `pine-unraid` (not an SSH command), then select that machine in the sidebar. Check the footer before configuring a model. Closing the Mac app leaves the container daemon running.

[Connection problems](help.md) · [Add an iPhone](ios.md)
