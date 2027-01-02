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

> **Existing deployment?** Read [Upgrades and backups](#upgrades-and-backups) first. The new template starts Caddy on ports 80 and 443 on all interfaces. Archer's port 17888 stays on the host loopback interface.

#### 1. Prepare the deployment files

```sh
git clone https://github.com/archersmart/release.git
cd release/docker
test -f .env || cp .env.example .env
openssl rand -hex 24
```

#### 2. Edit `.env`

- Paste the generated password into `ARCHER_DB_PASSWORD`. Keep the original password for an existing database.
- Set `ARCHER_TLS_HOST` to the hostname or IP users will visit, without a scheme, port or path. For a local trial, keep `localhost`. For local-only access, also set `ARCHER_TLS_HTTP_PORT=127.0.0.1:80` and `ARCHER_TLS_HTTPS_PORT=127.0.0.1:443`.
- If another proxy owns ports 80 and 443, set `COMPOSE_FILE=docker-compose.yml` to disable Caddy. The table below covers other certificate and database options.
- The default image is `archersmart/archer:latest`. To select the release candidate explicitly, set `ARCHER_VERSION=0.1.0-rc1`. A full `ARCHER_IMAGE` reference overrides the version. [Pin a digest](SECURITY.md) for production.

#### 3. Start and check the services

```sh
docker compose config -q
docker compose up -d
docker compose ps
curl -fsS http://127.0.0.1:17888/api/readyz
```

Retry the readiness check once PostgreSQL and Archer are both healthy. If it still fails, inspect `docker compose logs --tail 50 archer` and redact sensitive information before sharing logs.

In the default `internal` mode, Caddy issues the server certificate. Once it is ready, export the root certificate from the host and distribute it to client devices over a trusted channel. Share only `root.crt`. Keep the CA private key on the server.

```sh
docker compose cp caddy:/data/caddy/pki/authorities/local/root.crt ./archer-ca.crt
```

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

After trusting the internal root certificate on the client, open `https://<ARCHER_TLS_HOST>` (locally, `https://localhost`). Sign in as `admin` and change the password immediately. With Caddy disabled, use `http://127.0.0.1:17888` on the host and configure an [HTTPS reverse proxy](https://docs.archersmart.ai/latest/en/installation/https-and-proxy/) for team access.

#### Deployment options

| Scenario | Settings in `.env` |
| --- | --- |
| Internal HTTPS (default) | Use `ARCHER_TLS_MODE=internal`. Preserve the `caddy-data` volume to keep the same trusted root. |
| Public domain | Set `ARCHER_TLS_MODE=acme` and `ARCHER_TLS_HOST`. Point the domain at the server and make ports 80 and 443 reachable from the internet. |
| Existing certificate | Set `ARCHER_TLS_MODE=custom`. Provide the chain and key as `tls/server.crt` and `tls/server.key`, or set the directory using `ARCHER_TLS_DIR`. |
| Alternate HTTPS port | For example, set `ARCHER_TLS_HTTPS_PORT=0.0.0.0:8443` and `ARCHER_TLS_REDIRECT_PORT=:8443`. Include `:8443` in the browser URL. |
| External PostgreSQL 16+ | Set `ARCHERSMART_DATABASE_URL` for a direct connection or session-mode pooler. Use `COMPOSE_FILE=docker-compose.external-db.yml:docker-compose.tls.yml` for built-in HTTPS. Omit `:docker-compose.tls.yml` with an external proxy. |
| Host project terminals | Start the host terminal runner and append `:docker-compose.terminal.yml` to the current `COMPOSE_FILE` value. |

On Ubuntu 24.04 and later, if AppArmor blocks sandbox startup, have the host administrator install the [Archer AppArmor profile](docker/apparmor/archer-bwrap) using the instructions in that file. Set `ARCHER_APPARMOR_PROFILE=archer-bwrap` and recreate the Archer container.

<details>
<summary><strong>Custom images and offline installation</strong></summary>

- **Custom images.** Use the [Dockerfile template](docker/custom/Dockerfile.example) and [custom image guide](docker/custom/README.md) to add a corporate root certificate or extra packages. Set `ARCHER_IMAGE` in `.env` to the resulting image.
- **Offline deployment.** Transfer all images and deployment files to the offline host. Match the Archer image to the tag or digest in `.env`.
  ```sh
  # On a connected machine, choose linux/amd64 or linux/arm64.
  docker pull --platform linux/amd64 docker.io/archersmart/archer:latest
  docker pull --platform linux/amd64 postgres:16
  docker pull --platform linux/amd64 caddy:2-alpine
  docker save -o archer-images.tar docker.io/archersmart/archer:latest postgres:16 caddy:2-alpine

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

**Existing Compose installations.** Keep your original `.env`, project name and volume names. A default installation without `COMPOSE_FILE` retains its loopback port and does not start Caddy automatically. Check `docker compose config --services` before switching.

- For existing certificates, set `ARCHER_TLS_MODE=custom` and the actual `ARCHER_TLS_HOST`. Replace `ARCHER_TLS_CERT_FILE` and `ARCHER_TLS_KEY_FILE` with `server.crt` and `server.key` under `ARCHER_TLS_DIR`. To keep a hand-edited Caddyfile, set `ARCHER_TLS_CADDYFILE=./Caddyfile` explicitly.
- Once the default volumes exist, protect them with `ARCHER_DATA_VOLUME_EXTERNAL=true` and `ARCHER_POSTGRES_VOLUME_EXTERNAL=true`. If using Caddy, keep and back up `caddy-data` and `caddy-config` as well. Avoid `docker compose down -v`.
- The upgrade script uses one Compose file at a time. For built-in HTTPS, set `ARCHERSMART_PUBLIC_URL` (e.g. `https://archer.example.com`) and `ARCHERSMART_TRUSTED_HTTP_HOSTS` (e.g. `archer.example.com`) explicitly in `.env` to retain proxy settings during recreation. After the upgrade, run `docker compose up -d` with the full original configuration and verify HTTPS sign-in.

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
