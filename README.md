<p align="center">
  <a href="https://www.archersmart.ai/en/"><img src="./assets/archer-icon.png" alt="Archer website" width="96" height="96" /></a>
</p>

<h1 align="center">Archer</h1>

<p align="center">
  <strong>An industrial AI platform for manufacturing teams</strong>
</p>

<p align="center">
  <a href="https://docs.archersmart.ai/latest/en/"><img src="https://img.shields.io/badge/Docs-Archer-0969da?logo=readthedocs&amp;logoColor=white" alt="Archer docs" /></a>
  <a href="https://github.com/archersmart/release/actions/workflows/validate.yaml"><img src="https://github.com/archersmart/release/actions/workflows/validate.yaml/badge.svg" alt="Validate Release Kit" /></a>
  <a href="https://github.com/archersmart/release/releases"><img src="https://img.shields.io/github/v/release/archersmart/release?include_prereleases&amp;sort=date&amp;logo=github&amp;label=Release" alt="Latest release including prereleases" /></a>
  <a href="https://github.com/archersmart/release/releases"><img src="https://img.shields.io/github/downloads/archersmart/release/total?logo=github&amp;label=Downloads" alt="Total release downloads" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="Apache 2.0" /></a>
</p>

<p align="center">
  <strong>English</strong> · <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <a href="https://github.com/archersmart/release/releases">Download</a> ·
  <a href="https://docs.archersmart.ai/latest/en/quickstart/">Quick start</a> ·
  <a href="https://docs.archersmart.ai/latest/en/installation/desktop/">Desktop</a> ·
  <a href="https://docs.archersmart.ai/latest/en/installation/docker/">Docker Compose</a> ·
  <a href="https://docs.archersmart.ai/latest/en/upgrade/docker/">Server upgrades</a> ·
  <a href="https://docs.archersmart.ai/latest/en/">User guide</a> ·
  <a href="https://developers.archersmart.ai/">Developer docs</a>
</p>

Archer helps manufacturing teams query business data and check engineering documents. AI agents run tools according to [workspace permissions](https://docs.archersmart.ai/latest/en/user-guide/access/). This repository provides [desktop installers and CLI archives](https://github.com/archersmart/release/releases), [Docker Compose files](docker/) and a [host upgrade script](scripts/container/upgrade.sh).

## Choose how to use Archer

| Goal | Start here |
| --- | --- |
| Try Archer on your computer | [Install the desktop app](https://docs.archersmart.ai/latest/en/installation/desktop/) and choose **Continue locally**. The built-in service uses SQLite, so there is no database to install. |
| Join an existing team | Open the team server in a browser or select **Connect to another server** in the desktop app. [Sign in to the server](https://docs.archersmart.ai/latest/en/installation/web/) with your team account. |
| Host a team server | Deploy with [Docker Compose](https://docs.archersmart.ai/latest/en/installation/docker/) on Linux. Use the bundled PostgreSQL 16 database or connect to an existing PostgreSQL 16+ server. |
| Work from a terminal | Download the standalone CLI from [Releases](https://github.com/archersmart/release/releases). See [CLI sign-in](https://developers.archersmart.ai/reference/cli/authentication/) and [command examples](https://developers.archersmart.ai/reference/cli/operations/). |

## Manufacturing workflows

A [project](https://docs.archersmart.ai/latest/en/user-guide/projects-and-sessions/) keeps files, conversations and results together. Administrators can enable [industry workbenches](https://docs.archersmart.ai/latest/en/user-guide/workbenches/) and assign data sources for each workspace.

| Workbench | Example task |
| --- | --- |
| [Smart sales](https://docs.archersmart.ai/latest/en/user-guide/workbenches/sales-orders/) | Turn a customer's spreadsheet into a draft order and check quantities and delivery dates against earlier orders. |
| [Equipment management](https://docs.archersmart.ai/latest/en/user-guide/workbenches/equipment/) | Compare readings before and after an alarm, consult the equipment manual and verify the repair. |
| [Smart R&D](https://docs.archersmart.ai/latest/en/user-guide/workbenches/research/) (experimental) | Start with a sketch, inspect the 3D model and mark up an engineering drawing. |
| APS collaboration | Compare available capacity with the due dates of open work orders. |
| Smart supply chain | Identify material shortages by comparing inventory with production requirements. |

## Platform architecture

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./assets/architecture-en-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="./assets/architecture-en-light.svg" />
  <img alt="Clients, workbenches and bots connect to enterprise systems, documents and models through ontology, knowledge and memory, agent runtime and RSI." src="./assets/architecture-en-light.svg" />
</picture>

Tomorrow's work order needs 100 parts, but only 60 are in stock. A planning bot can flag the 40-part shortage while a purchasing bot checks inbound deliveries. Both use the same business rules, with access limited to the data and tools each bot is authorized to use.

- The **business ontology** connects orders, work orders and materials from [databases](https://docs.archersmart.ai/latest/en/user-guide/data-sources/) and [APIs](https://docs.archersmart.ai/latest/en/user-guide/api/). [Semantic models](https://docs.archersmart.ai/latest/en/user-guide/semantic-modeling/) define shared metrics.
- **Knowledge and memory** keep project context available. Ask a question with `@Wiki` and follow a citation to the original manual in the [knowledge base](https://docs.archersmart.ai/latest/en/user-guide/wiki/).
- The **agent runtime** applies workspace permissions to [models](https://docs.archersmart.ai/latest/en/user-guide/models/), [skills](https://docs.archersmart.ai/latest/en/user-guide/skills/) and tools. Queries are read-only. Submitting an approved order to ERP requires a separately configured action with an [external write record](https://developers.archersmart.ai/reference/data/operation-records/).
- **[Recursive self-improvement (RSI)](https://docs.archersmart.ai/latest/en/user-guide/rsi-self-improvement/)** helps teams review outcomes and refine rules and skills, such as adjusting a shortage alert after repeated delivery delays.

Use [time series forecasting and backtesting](https://developers.archersmart.ai/reference/models/time-series-forecasting/) to evaluate demand forecasts. [Schedule](https://docs.archersmart.ai/latest/en/user-guide/automation/) shift reports for [messaging channels](https://docs.archersmart.ai/latest/en/user-guide/channels/) such as Feishu, WeCom and Slack. See the [architecture guide](https://developers.archersmart.ai/reference/architecture/) for component details.

<details>
<summary><strong>Supported data sources, model providers and messaging channels</strong></summary>

| Category | Integrations |
| --- | --- |
| Data sources | MySQL, PostgreSQL, SQL Server, SQLite, ClickHouse, MongoDB, Redis, REST APIs and Swagger definitions |
| Model providers | DeepSeek, OpenAI, Gemini, Qwen and private OpenAI-compatible endpoints |
| Messaging | Feishu, WeCom, DingTalk, WeChat, QQ, Slack, Telegram, Discord and WhatsApp. Supported conversation types vary by platform. |

</details>

<details>
<summary><strong>Screenshots · Semantic relations and the project workbench</strong></summary>

<p><strong>Semantic relations</strong> — compare active relationships with suggested joins before approving them.</p>
<img src="./assets/semantic-relation-graph.png" alt="Semantic Relation Graph" />

<p><strong>Project workbench</strong> — review a shift handover, the selected permissions and the tools used.</p>
<img src="./assets/workbench-chat.png" alt="Archer Project Workbench" />

</details>

## Quick start

### Desktop app

Choose a version on [GitHub Releases](https://github.com/archersmart/release/releases) and expand **Assets**. Available packages vary by release. Check the [system requirements](https://docs.archersmart.ai/latest/en/installation/requirements/) and [desktop installation guide](https://docs.archersmart.ai/latest/en/installation/desktop/) before downloading.

| System | Package | Installation |
| --- | --- | --- |
| macOS | `.dmg` for Apple Silicon (`arm64`) or Intel (`x64`) | Open the disk image and drag Archer into Applications. |
| Windows | `.exe` | Run the installer. |
| Linux | `.AppImage` | Make the downloaded file executable, then launch it. |

Select a chat model in **Settings → Models**, create a project and start a conversation. Try this question before connecting any enterprise data.

> A customer ordered 120 brackets. We shipped 80 on Monday and 25 on Wednesday. How many are left to ship?

The answer is **15** (120 − 80 − 25). Follow the [quickstart](https://docs.archersmart.ai/latest/en/quickstart/) to connect your team's data.

### Docker Compose for teams

Use a Linux host (`amd64` or `arm64`) with Docker Engine and Docker Compose v2. Plan for at least 4 CPU cores, 8 GB of RAM and 200 GB of free local or block storage. Rootless Docker and NFS volumes are unsupported. See the [Docker deployment guide](https://docs.archersmart.ai/latest/en/installation/docker/).

#### 1. Clone the deployment manifests

```sh
git clone https://github.com/archersmart/release.git
cd release/docker
```

#### 2. Configure the database password

```sh
test -f .env || cp .env.example .env
openssl rand -hex 24
```

For a new installation, paste the generated secret into `ARCHER_DB_PASSWORD=` in `.env`. Keep the existing value if the database has already been initialized.

#### 3. Start Archer and PostgreSQL 16 and check readiness

```sh
docker compose up -d
docker compose ps
curl -fsS http://127.0.0.1:17888/api/readyz
```

If the first probe fails during startup, wait for both services to be healthy and retry. A ready server returns `ok`.

#### 4. Retrieve the initial `admin` password and sign in

Check the service command with `docker compose ps --no-trunc` and run the matching command below.

**Images running `archer server`**

```sh
docker compose exec archer docker-entrypoint.sh archer bootstrap-password
```

**Images running `agentd`**

```sh
docker compose exec archer docker-entrypoint.sh agentd bootstrap-password
```

On the Docker host, open `http://127.0.0.1:17888`, sign in as `admin`, and change the password immediately.

The default port listens on the host loopback interface. For access from other computers, configure an [HTTPS reverse proxy](https://docs.archersmart.ai/latest/en/installation/https-and-proxy/) and sign in using the server hostname.

> **Protect production volumes.** After Compose creates `archer_archer-data` and `archer_postgres-data`, uncomment `ARCHER_DATA_VOLUME_EXTERNAL=true` and `ARCHER_POSTGRES_VOLUME_EXTERNAL=true` in `.env` so Compose treats those volumes as external and preserves them during `docker compose down -v`. See [Backup & Recovery](https://docs.archersmart.ai/latest/en/installation/backup-and-recovery/) to back up `storage_dek` and `.env` offline alongside your database backups.

<details>
<summary><strong>More Docker options · External PostgreSQL, HTTPS, host terminals, custom images and offline installation</strong></summary>

- **External PostgreSQL 16+.** Set `ARCHERSMART_DATABASE_URL` in `.env`. Use a direct connection or a session-mode pooler. Transaction pooling is unsupported.
  ```sh
  docker compose -f docker-compose.external-db.yml up -d
  ```
- **[HTTPS with Caddy](https://docs.archersmart.ai/latest/en/installation/https-and-proxy/).** Copy `Caddyfile.example` to `Caddyfile`, install the certificate and key at `tls/server.crt` and `tls/server.key`, and set `ARCHERSMART_TRUSTED_HTTP_HOSTS` in `.env`. Choose the command for your database.
  ```sh
  # With bundled PostgreSQL
  docker compose -f docker-compose.yml -f docker-compose.tls.yml up -d

  # With external PostgreSQL
  docker compose -f docker-compose.external-db.yml -f docker-compose.tls.yml up -d
  ```
- **Host project terminals.** Start the host terminal runner and add `-f docker-compose.terminal.yml`.
- **Custom images.** Use the [Dockerfile template](docker/custom/Dockerfile.example) and [custom image guide](docker/custom/README.md) to add a corporate root certificate or extra packages. Set `ARCHER_IMAGE` in `.env` to the resulting image.
- **Offline deployment.** Transfer both images and the deployment files to the offline host.
  ```sh
  # On a connected machine, choose linux/amd64 or linux/arm64.
  docker pull --platform linux/amd64 docker.io/archersmart/archer:latest
  docker pull --platform linux/amd64 postgres:16
  docker save -o archer-images.tar docker.io/archersmart/archer:latest postgres:16

  # Copy archer-images.tar and release/ to the offline host and configure docker/.env.
  docker load -i archer-images.tar
  cd release/docker && docker compose up -d --pull never
  ```

</details>

### Standalone CLI

Choose a CLI archive and `checksums.txt` from the same [release](https://github.com/archersmart/release/releases). This example uses Linux x86-64. Adjust `TAG` and `TARGET` to match the published assets, such as `linux-arm64`, `darwin-arm64` or `darwin-x64`. Run the commands in an empty directory.

```sh
TAG=v0.1.0-rc1
VERSION=${TAG#v}
TARGET=linux-amd64
archive="archer-${VERSION}-${TARGET}.tar.gz"
base="https://github.com/archersmart/release/releases/download/${TAG}"
curl -fsSLO "$base/$archive" && curl -fsSLO "$base/checksums.txt"
```

Use the [checksum command](SECURITY.md) for your system. Extract the archive only after you see `OK` for that exact filename.

```sh
# Linux
sha256sum -c checksums.txt --ignore-missing
```

```sh
# macOS
shasum -a 256 -c checksums.txt --ignore-missing
```

```sh
tar -xzf "$archive" && ./archer --version
```

## Upgrades and backups

**Desktop app.** Check for updates in **Settings → About**. Archer verifies the signed manifest and the installer checksum. For an intranet mirror, see [desktop updates](https://docs.archersmart.ai/latest/en/upgrade/desktop/) and [signature verification](SECURITY.md).

**Docker server.** [Back up the database, data volume and encryption key](https://docs.archersmart.ai/latest/en/installation/backup-and-recovery/) and keep a secure copy of `.env`. Follow the [upgrade guide](https://docs.archersmart.ai/latest/en/upgrade/docker/) from `release/docker` on the host. The following example assumes bundled PostgreSQL.

1. Set `TARGET_VERSION` to the target version without the leading `v`. Confirm the volume name before running preflight. Replace the default name for a custom volume or use `--data-dir` for a bind mount.

   ```sh
   export ARCHER_DATA_VOLUME=archer_archer-data
   archer server upgrade --target-version "${TARGET_VERSION:?Set TARGET_VERSION}" --dry-run
   ```

2. After preflight passes, set `IMAGE` to the target image and `DIGEST` to its `sha256:…` digest. Supply the platform administrator token through `ARCHER_TOKEN` and run the upgrade.

   ```sh
   archer server upgrade --target-version "${TARGET_VERSION:?Set TARGET_VERSION}" \
     --image "${IMAGE:?Set IMAGE}" --digest "${DIGEST:?Set DIGEST}" \
     --compose-file ./docker-compose.yml --env-file ./.env
   ```

If the CLI is unavailable, replace `archer server upgrade` with `bash ../scripts/container/upgrade.sh` and keep the same arguments. The script drains running tasks, takes a snapshot and checks health and version after restart. It attempts rollback if verification fails.

## Documentation and support

- [User guide](https://docs.archersmart.ai/latest/en/) · [Developer docs](https://developers.archersmart.ai/)
- [Release notes](https://docs.archersmart.ai/latest/en/release-notes/) · [GitHub Releases](https://github.com/archersmart/release/releases)
- [Troubleshooting](https://docs.archersmart.ai/latest/en/troubleshooting/) · [FAQ](https://docs.archersmart.ai/latest/en/faq/)
- [GitHub Issues](https://github.com/archersmart/release/issues) · [Support](SUPPORT.md)
- [Security reports and integrity checks](SECURITY.md)

## License

Deployment manifests, configuration templates, and helper scripts in this repository are licensed under the [Apache License 2.0](LICENSE). Prebuilt Archer desktop installers, CLI binaries, and container images distributed via GitHub Releases and Docker Hub are governed by the Archer product license terms.
