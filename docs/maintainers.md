# Packaging and releases

## Release checks

The workflow checks the `latest` and `next` npm channels every six hours and rebuilds on packaging pushes or manual dispatch. Schedules skip unchanged upstream versions. Dispatch manually for base image refreshes. GitHub may suspend scheduled runs after 60 days of public repository inactivity. Package visibility must be public for anonymous pulls, and the repository needs Actions write access to the linked GHCR package.

If jobs stay queued, inspect runner assignment, billing/concurrency limits and [GitHub Status](https://www.githubstatus.com/). A job with no assigned runner has not executed Docker or the test suite. Keep the run URL for GitHub Support. Cancel superseded queued builds before a manual publish so older releases do not replace newer ones.

### Local stable release fallback

From a clean checkout on a trusted machine with Docker, Bash, OpenSSH, npm and an authenticated GHCR publisher, run in Bash. Review the resolved version before pushing. Never commit registry credentials. Forks must change the namespace in the image label and template too.

```bash
set -euo pipefail
version=$(npm view @pmndre/pine@latest version)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
image=ghcr.io/danls/pine-unraid
docker build --pull --platform linux/amd64 --build-arg PINE_VERSION="$version" -t "$image:$version" .
bash smoke.sh "$image:$version"
docker push --platform linux/amd64 "$image:$version"
docker tag "$image:$version" "$image:latest"
docker push --platform linux/amd64 "$image:latest"
```

The smoke test creates disposable keys and storage. It checks clean startup with SSH disabled, recreation with retained data, public-key authentication and three forwarded health requests. It does not emulate a real mobile app or Tailscale. Confirm anonymous access and compare the published manifest digest. Version tags identify the upstream version, not an immutable packaging build.

## Community Apps submission checklist

- [ ] Review the [current Unraid submission guidance](https://forums.unraid.net/topic/101424-how-to-publish-docker-templates-to-community-applications-on-unraid/) and search for duplicate listings.
- [ ] Import the raw XML on a clean Unraid server. Verify the icon, category, description, support link, path, optional key field and disabled privileged mode. No WebUI or port mapping is required.
- [ ] Test console-only and per-container Tailscale setups, Mac and iPhone access, key removal, appdata persistence after an upgrade, and recovery from backup.
- [ ] Confirm the current stable image pulls anonymously on amd64 and automated release jobs finish successfully. Confirm the support channel and maintainer contact.
- [ ] Review upstream attribution, disclaimer and support obligations. Submit the public template repository for review only after maintainer sign-off. A public repository is not a Community Apps listing.
