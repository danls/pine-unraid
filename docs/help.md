# Troubleshooting

| Symptom | What to check |
| --- | --- |
| Tailscale cannot detect a persistent directory | Set **Tailscale advanced settings → State Directory** to `/root/.pine/.tailscale_state`, inside the persistent appdata mount. Apply and authenticate the container if prompted. |
| Could not resolve hostname | Check `tailscale status` or the Tailscale admin console. Use the **container's** 100.x address instead of a short MagicDNS name. The NAS is a different device. |
| Port already in use | With per-container Tailscale remove the host mapping. Otherwise choose another free host port, keeping container port 2222. |
| Connection refused or timeout | Confirm the container is healthy and logs say SSH is enabled. Check both devices are on the same tailnet, policy allows TCP 2222, and the SSH address is the container's. Do not enable Funnel. |
| Too many authentication failures | Use `IdentitiesOnly yes` with the correct `IdentityFile` in the [Mac alias](mac.md). Test `ssh -o IdentitiesOnly=yes -i ~/.ssh/pine_unraid -p 2222 root@100.100.100.20 'command -v pine'` with your actual address. |
| Permission denied or desktop asks for a password | Verify each public key starts with `ssh-ed25519`, is complete, and is separated from the next with a semicolon. Check the logged key count. Load the Mac key into the agent and repeat the BatchMode check. |
| Host fingerprint changed | Stop and verify the container address and appdata mount. Check the fingerprint in Unraid before updating any saved host identity. |
| No web UI | Expected. Port 7463 is an internal loopback API. Use the app's SSH connection or run `pine` in the container console. |
| Initial startup is slow | Check the logs for Chromium downloads. Internet access is required; SSH starts after initialization. |
| `bubblewrap` cannot create a namespace | Docker isolation is the default boundary. Normal owner chat can use auto mode. Safe agents and external-event runs lack shell access; command sources, ACP, worktrees and folder undo may be unavailable. Don't enable privileged mode just to clear the warning. |

## Peer signaling

`[pine:peers] peer host listening` refers to Pine's WebRTC meeting service. It does not indicate that Unraid published a Docker port. To opt out of WebRTC peer connections and LAN discovery, the owner can use Pine's authenticated `POST /peers/settings` endpoint with `{"enabled":false,"visible":false}`. This is separate from SSH and Tailscale's own networking and relays.

Run the following **only in the Pine container console** using the default loopback API. It supplies the authorization header on stdin without printing the local credential or placing it on the command line. Do not enable shell tracing or share authentication material.

```sh
{ printf 'Authorization: Bearer '; cat /root/.pine/data/http-token; printf '\n'; } | \
  curl --noproxy '*' -fsS -H @- -H 'Content-Type: application/json' \
  --data '{"enabled":false,"visible":false}' -o /dev/null \
  http://127.0.0.1:7463/peers/settings
```

Check `pine peer status` locally for disabled peer settings. Restart and check fresh logs if needed. To re-enable both, change both values to `true`. The setting persists in appdata. No Docker environment variable is required.

[Back to installation](../README.md)
