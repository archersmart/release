# Optional main updates for Docker Compose

[简体中文](../../scripts/container/main-cd.md)

The default deployment does not install or activate the updater. The standalone Go binary checks the signed `archersmart/archer:main` image every five minutes when the timer is active. It only verifies and prefetches by default. Automatic switching waits until the server is idle.

## Requirements

- A Linux AMD64 or ARM64 host with Docker Engine, Compose v2+, systemd, Bash, tar, curl, sha256sum and CA certificates. No Go toolchain or Python runtime is needed. The updater needs Docker privileges on the host. Never mount the Docker socket inside Archer.
- A single instance with the [bundled PostgreSQL stack](../docker-compose.yml) and a dedicated database and volume. Reserve enough disk space for both images, the database dump and the entire state volume. Keep shared, SQLite or external database deployments in observation mode.
- A trusted Ed25519 public key in PEM format from the image publisher. Obtain an admin API key for the loopback Archer endpoint. Slack is optional.
- The running server must return `X-Archer-Drain-Ownership: 1` on authenticated `GET /api/server/drain`. Older installations need a supervised manual upgrade first.

## Install

Use a [stable release](https://github.com/archersmart/release/releases) containing both Linux upgraders. Obtain the SHA-256 for your architecture from a trusted source, such as the verified signed `checksums.txt`. This checksum authenticates the download only if you trust its source. The updater uses a separate public key to verify application images.

Run these commands as an administrator from the checkout root. Set `VERSION` to the release tag including the leading `v` and `SHA256` to the verified checksum. The installer selects `archer-upgrader-linux-amd64` or `archer-upgrader-linux-arm64`. You can pass the path to a local binary instead of the tag.

```sh
docker/systemd/install.sh "$VERSION" "$SHA256"
/usr/local/bin/archer-upgrader --help
```

The installer preserves existing configuration and does not start the timer. If replacing a previous installation, stop the timer, finish any active transaction with the previous tool, and check for old systemd overrides before restarting.

Edit `/etc/archer-cd/config.json` using the [example](config.example.json).
Set the absolute deployment directory and list every active Compose file in order, including the TLS overlay when using Caddy. Explicit files override `COMPOSE_FILE`.
Set the loopback API URL and supply the public key, admin token and Slack webhook in separate files readable only by the service account. Keep secrets outside the checkout and the application container. Omit `slack` to queue notifications locally.

## Observe, then enable

```sh
archer-upgrader check
archer-upgrader status
systemctl enable --now archer-main-cd.timer
systemctl list-timers archer-main-cd.timer
```

1. Pin the **currently running** image in the deployment's `.env` using one `ARCHER_IMAGE=docker.io/archersmart/archer@sha256:…` line.
2. Set `initialCommit` to the full commit from `/api/version`. Set `firstSequence` to the reviewed target sequence reported by `check`. Confirm storage ownership and rehearse backup and recovery on an isolated copy before setting `dedicatedDatabase` to true.
3. Stop the timer and run `archer-upgrader upgrade` under supervision. Check login, files and tasks. A cold snapshot extends downtime.
4. Use `systemctl edit archer-main-cd.service` to add this override, then restart the timer.

```ini
[Service]
ExecStart=
ExecStart=/usr/local/bin/archer-upgrader upgrade --config /etc/archer-cd/config.json
```

## Stop or recover

Run `systemctl disable --now archer-main-cd.timer` to stop new checks. Let the current switch finish. Do not run a concurrent Compose replacement.

Failed uncommitted trials can **replace the dedicated database and all files in the runtime volume** with the pre-upgrade snapshot. The updater quarantines the bad digest. Use `archer-upgrader status` to inspect the journal. After interruption, `upgrade` first resumes the pending operation. The `rollback` command only accepts a pending, uncommitted trial. Once activation has been authorized it refuses to overwrite newer writes. If recovery pauses, preserve the journal, images, snapshots and data for investigation.
