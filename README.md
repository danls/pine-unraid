# Pine on Unraid

Unofficial Linux/amd64 container for [pmndre/pine](https://github.com/pmndre/pine). This runs a new, independent Pine daemon, not a copy of your desktop installation.

## Install

Once the GHCR image is public, use **Docker → Add Container** in Unraid. Set Name to `pine`, Repository to `ghcr.io/danls/pine-unraid:latest`, Network to `bridge`, and leave Privileged off. Add one read/write path from `/mnt/user/appdata/pine` to `/root/.pine`. In Advanced View set Extra Parameters to `--shm-size=1g`. Apply, then enable Autostart on the Docker page.

Alternatively, save [pine.xml](pine.xml) as `/boot/config/plugins/dockerMan/templates-user/my-pine.xml` on the Unraid flash drive, then select `pine` under user templates in **Add Container**. Review the paths before applying.

First startup needs internet access for Chromium. Check the container logs and wait for healthy status. Open **Docker → pine → Console**, enter `pine`, and follow the model setup prompts. For a ChatGPT account you can run `pine login openai-codex` in the console before opening the TUI. Do not paste credentials into issues or logs. The daemon stays running when you disconnect.

## Isolation

No host ports, Docker socket, host network or privileged mode are needed. The loopback health API is not a web UI. The image runs as container root. Treat every writable mount as accessible to agents. Protect appdata from network shares and back it up securely. Mount additional directories read-only where possible. Without extra sandbox rights, safe agents and external event runs lack shell access; command sources, ACP, worktrees and folder undo may be unavailable.

## Updates and recovery

GitHub Actions checks npm's `latest` and `next` tags every six hours, and rebuilds on pushes to main or manual dispatch. It tests each channel independently with an empty volume and again after container recreation before pushing. A scheduled check skips unchanged Pine versions. Manually dispatch for base image refreshes. GitHub may disable schedules after 60 days without repository activity on a public repo.

Use Unraid's Check for Updates and Update buttons for `:latest`, or opt into `:next` for previews. Version tags such as `:0.110.0` select a Pine release, not an immutable OS build. Record the image digest for exact rollbacks. Stop the container and back up appdata before upgrading. To revert, restore the matching backup and select the previous image digest. Don't use `pine update` inside the container: container recreation discards changes outside the mount.

## Maintainers

Allow Actions to write packages. After the first successful push, check the GHCR package visibility; new packages are typically private even for public repos. To allow anonymous pulls, set the package to public in GitHub package settings. Forks must also change the repository references in the Dockerfile and XML.

Local test: build with `docker build --platform linux/amd64 --build-arg PINE_VERSION=0.110.0 -t pine-unraid:test .` and run `bash smoke.sh pine-unraid:test`. The test creates and removes its own disposable Docker volume.
