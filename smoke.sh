#!/usr/bin/env bash
set -euo pipefail
image=${1:?supply image:tag}
name="pine-smoke-$$"
tmp=$(mktemp -d)
volume=$(docker volume create)
cleanup() {
  docker rm -f "$name" >/dev/null 2>&1 || true
  docker volume rm "$volume" >/dev/null
  rm -rf "$tmp"
}
trap cleanup EXIT
for device in mac1 mac2 mobile; do ssh-keygen -q -t ed25519 -N '' -f "$tmp/$device"; done
opts=(-p 127.0.0.1::2222)
for pass in first recreate; do
  if [[ $pass == recreate ]]; then
    opts+=(-e "PINE_SSH_PUBLIC_KEYS=$(cat "$tmp/mac1.pub"); $(cat "$tmp/mac2.pub");$(cat "$tmp/mobile.pub")")
  fi
  docker run --platform linux/amd64 -d --name "$name" -v "$volume:/root/.pine" "${opts[@]}" "$image"
  for ((i=0;i<100;i++)); do
    [[ $(docker inspect -f '{{.State.Running}}' "$name") == true ]] || break
    if docker exec "$name" curl -fsS --max-time 3 http://127.0.0.1:7463/health >/dev/null 2>&1; then break; fi
    sleep 3
  done
  docker exec "$name" curl -fsS http://127.0.0.1:7463/health >/dev/null || { docker logs "$name"; exit 1; }
  if [[ $pass == first ]]; then
    docker exec "$name" touch /root/.pine/.persistence-test
    docker exec "$name" sh -c '! pgrep -x sshd'
    docker logs "$name" 2>&1 | grep -F '[pine-unraid] SSH: disabled'
  else
    docker exec "$name" test -f /root/.pine/.persistence-test
    docker logs "$name" 2>&1 | grep -F 'SSH: enabled | TCP 2222 | public keys: 3'
    docker logs "$name" 2>&1 | grep -F 'Verify host fingerprint: SHA256:'
    port=$(docker port "$name" 2222/tcp | cut -d: -f2)
    printf '[127.0.0.1]:%s ' "$port" > "$tmp/known"
    docker exec "$name" cat /root/.pine/desktop-ssh/host_ed25519.pub >> "$tmp/known"
    docker exec "$name" /usr/sbin/sshd -T -f /run/pine-sshd.conf | grep -x 'authenticationmethods publickey'
    for device in mac1 mac2 mobile; do
      client=(ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -o "UserKnownHostsFile=$tmp/known" -o StrictHostKeyChecking=yes -p "$port" -i "$tmp/$device")
      "${client[@]}" root@127.0.0.1 'command -v pine'
      printf 'GET /health HTTP/1.0\r\nHost: localhost\r\n\r\n' | "${client[@]}" -W 127.0.0.1:7463 root@127.0.0.1 | grep 'HTTP/1.[01] 200'
    done
  fi
  docker stop -t 30 "$name"
  docker rm "$name"
done
