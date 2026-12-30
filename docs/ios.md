# Connect Pine for iOS

### 1. Get the phone's public key

Install Pine and Tailscale on the iPhone. Join the same tailnet as the container. In Pine open **Settings → Pair → This device's key** and copy the public key. Pine creates this key on the phone; don't transfer your Mac's private key.

Add the public line to `PINE_SSH_PUBLIC_KEYS` in [Unraid](../README.md#quick-start-tailscale--ssh). Keep existing keys and separate them with semicolons. Apply the change and wait for Pine to start.

### 2. Connect directly

1. Allow Local Network access if prompted. Open **Settings → Pair** or **Or connect to a server over SSH**.
2. Enter `root@100.100.100.20:2222`, replacing the example IP with the container's Tailscale IP. A Mac SSH alias isn't available on the phone. For LAN-only setups use the NAS address and mapped host port instead.
3. Tap **Add**. Compare the SHA256 fingerprint with the one in the container logs. Trust only an exact match. Select the remote machine at the bottom of the sidebar.

Use regular SSH over Tailscale, not the keyless Tailscale SSH feature. The Mac can be off. If the phone's key changes, remove the old public key and add the replacement in Unraid. [Troubleshooting](help.md)
