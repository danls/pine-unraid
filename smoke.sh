#!/usr/bin/env bash
set -euo pipefail
image=${1:?supply image:tag}
name="pine-smoke-$$"
volume=$(docker volume create)
cleanup() {
  docker rm -f "$name" >/dev/null 2>&1 || true
  docker volume rm "$volume" >/dev/null
}
trap cleanup EXIT
for pass in first recreate; do
  docker run --platform linux/amd64 -d --name "$name" -v "$volume:/root/.pine" "$image"
  for ((i=0;i<100;i++)); do
    [[ $(docker inspect -f '{{.State.Running}}' "$name") == true ]] || break
    if docker exec "$name" curl -fsS --max-time 3 http://127.0.0.1:7463/health >/dev/null 2>&1; then break; fi
    sleep 3
  done
  docker exec "$name" curl -fsS http://127.0.0.1:7463/health >/dev/null || { docker logs "$name"; exit 1; }
  if [[ $pass == first ]]; then
    docker exec "$name" touch /root/.pine/.persistence-test
  else
    docker exec "$name" test -f /root/.pine/.persistence-test
  fi
  docker stop -t 30 "$name"
  docker rm "$name"
done
