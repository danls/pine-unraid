#!/bin/sh
set -eu
umask 077
mkdir -p /root/.pine
pine init --yes </dev/null
if [ -n "${PINE_SSH_PUBLIC_KEYS:-}" ]; then
  install -d -m 0755 /run/sshd
  : > /run/pine-authorized-keys
  printf '%s\n' "$PINE_SSH_PUBLIC_KEYS" | tr ';' '\n' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' > /run/pine-key-list
  while IFS= read -r key; do
    [ -n "$key" ] || continue
    printf '%s\n' "$key" > /run/pine-client.pub
    if [ "$(wc -l < /run/pine-client.pub)" -ne 1 ] || ! grep -Eq '^ssh-ed25519 [A-Za-z0-9+/]+={0,2}( |$)' /run/pine-client.pub || ! ssh-keygen -l -f /run/pine-client.pub >/dev/null; then
      echo 'PINE_SSH_PUBLIC_KEYS requires Ed25519 public keys separated by semicolons or newlines' >&2
      exit 1
    fi
    cat /run/pine-client.pub >> /run/pine-authorized-keys
  done < /run/pine-key-list
  test -s /run/pine-authorized-keys
  host=/root/.pine/desktop-ssh/host_ed25519
  mkdir -p /root/.pine/desktop-ssh
  if [ ! -f "$host" ]; then ssh-keygen -q -t ed25519 -N '' -f "$host"; fi
  cat > /run/pine-sshd.conf <<EOF
Port 2222
HostKey $host
UsePAM yes
PermitRootLogin prohibit-password
AllowUsers root
AuthorizedKeysFile /run/pine-authorized-keys
AuthenticationMethods publickey
PasswordAuthentication no
KbdInteractiveAuthentication no
AllowTcpForwarding local
PermitOpen 127.0.0.1:7463 localhost:7463 [::1]:7463
AllowStreamLocalForwarding no
AllowAgentForwarding no
X11Forwarding no
SetEnv PATH=/usr/local/bin:/usr/bin:/bin
EOF
  /usr/sbin/sshd -f /run/pine-sshd.conf
  count=$(grep -c '^ssh-ed25519 ' /run/pine-authorized-keys)
  fingerprint=$(ssh-keygen -lf "$host.pub" | awk '{print $2}')
  echo "[pine-unraid] SSH: enabled | TCP 2222 | public keys: $count"
  echo "[pine-unraid] Verify host fingerprint: $fingerprint"
  echo '[pine-unraid] Per-container Tailscale: use root@<container-tailnet-IP>:2222, no host port required.'
else
  echo '[pine-unraid] SSH: disabled | set PINE_SSH_PUBLIC_KEYS to enable device access.'
fi
exec pine start
