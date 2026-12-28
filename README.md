<p align="center">
  <img src="./assets/archer-icon.png" alt="Archer" width="84" />
</p>

<h1 align="center">Archer</h1>

<p align="center">
  <strong>Industrial AI Platform for Manufacturing — Make factory and equipment operations simpler and smarter.</strong>
</p>

<p align="center">
  <a href="https://github.com/archersmart/release/actions/workflows/validate.yaml"><img src="https://github.com/archersmart/release/actions/workflows/validate.yaml/badge.svg" alt="Validate Release Kit" /></a>
  <a href="https://github.com/archersmart/release/releases"><img src="https://img.shields.io/github/v/release/archersmart/release?label=release" alt="Releases" /></a>
  <a href="https://github.com/archersmart/release/releases"><img src="https://img.shields.io/github/downloads/archersmart/release/total" alt="Downloads" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="License" /></a>
</p>

<p align="center">
  <strong>English</strong> · <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <a href="https://docs.archersmart.ai/">Documentation</a> ·
  <a href="https://docs.archersmart.ai/quickstart/">Quick Start</a> ·
  <a href="https://docs.archersmart.ai/installation/desktop/">Desktop App</a> ·
  <a href="https://docs.archersmart.ai/installation/docker/">Docker Deployment</a> ·
  <a href="https://docs.archersmart.ai/upgrade/docker/">Upgrades</a>
</p>

---

**Archer** is an enterprise Industrial AI platform built for manufacturing organizations. It unifies structured operational data, unstructured engineering knowledge, multi-model AI services, and team collaboration on one governed foundation—so engineering, planning, supply chain, operations, and management teams work from the same trusted facts and metric definitions (Industrial Ontology).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./assets/architecture-en-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="./assets/architecture-en-light.svg" />
  <img alt="Archer Three-Layer Architecture" src="./assets/architecture-en-light.svg" />
</picture>

## Key Capabilities

- **[Zero-Invasion Read-Only Data Access](https://docs.archersmart.ai/user-guide/data-sources/):** Connect directly to major SQL/NoSQL databases and REST / Swagger APIs without ETL pipelines or modifying existing ERP, MES, WMS, or EAM systems. Non-`SELECT` writes are blocked at the core, credentials stay isolated per workspace, and connection health is monitored continuously.
- **[Semantic Modeling (Industrial Ontology)](https://docs.archersmart.ai/user-guide/semantic-modeling/):** Map physical tables and business APIs into plant-wide dimensions, measures, and cross-table relationships so different teams never calculate conflicting numbers for the same KPI. AI suggests descriptions and joins that take effect only after human review, with zero-SQL query previews.
- **[Traceable Wiki Knowledge Base](https://docs.archersmart.ai/user-guide/wiki/):** Ingest PDFs, Office documents, SOPs, equipment manuals, and public web pages into compiled summaries, entities, concepts, and a knowledge graph. Cite sources inline with `@Wiki` during conversations and capture verified answers back into the knowledge base in one click.
- **[Unified Project Workbench & Controlled Execution](https://docs.archersmart.ai/user-guide/projects-and-sessions/):** Organize daily work by `Workspace → Project → Session` with persistent project memory, reusable Skills, file attachments, and tiered permission modes (`Read-Only`, `Workspace Write`, `Full Access`) backed by human approval prompts and execution telemetry.
- **[Omnichannel Messaging](https://docs.archersmart.ai/user-guide/channels/) & [Scheduled Automation](https://docs.archersmart.ai/user-guide/automation/):** Embed enterprise agents into daily chats across major messaging platforms (Lark/Feishu, WeCom, DingTalk, Slack, WeChat, QQ, Telegram, Discord, WhatsApp, and more) and automate shift handovers, anomaly summaries, and weekly digests in natural language.
- **[Sovereign Deployment & Multi-Workspace Governance](https://docs.archersmart.ai/user-guide/access/):** Run locally on your desktop or deploy privately in air-gapped on-premises Linux environments via Docker Compose. Multi-workspace tenant isolation, role-based access control (RBAC), audit logs, and model-neutral provider routing are built in.

<details>
<summary><strong>Product Screenshots (Semantic Relation Graph · Project Workbench)</strong></summary>

<p><strong>Semantic Relation Graph (Industrial Ontology)</strong> — review active cross-table relations vs. AI-suggested joins before publishing to workbenches:</p>
<img src="./assets/semantic-relation-graph.png" alt="Semantic Relation Graph" />

<p><strong>Project Workbench &amp; Controlled Execution</strong> — structured shift handover analysis with permission mode, latency, and tool trace visibility:</p>
<img src="./assets/workbench-chat.png" alt="Archer Project Workbench" />

</details>

## Industry Workbenches

Beyond the general project workbench, Archer ships role-oriented workbenches tailored to core manufacturing workflows. Every workbench shares the same governed data sources, semantic models, and Wiki knowledge base according to workspace permissions:

| Workbench | Focus Area |
| --- | --- |
| **Smart R&D** | CAD drawings & engineering document comprehension, process specification lookup, and design knowledge capture. |
| **APS Collaboration** | Production scheduling inquiries, capacity verification, and work-order delivery coordination grounded in live business data. |
| **Smart Supply Chain** | Cross-department inventory visibility, material kitting checks, and procurement anomaly analysis. |
| **Smart Sales** | Business performance analysis, order follow-up, and customer collaboration using one consistent metric catalog. |
| **Equipment Management** | Equipment registry, telemetry trends, maintenance manuals, root-cause troubleshooting, and shift inspections. |
| **Forecasting Models** | Dedicated time-series forecasting models running on unified enterprise metric definitions. |

## Supported Ecosystem

| Category | Supported Integrations |
| --- | --- |
| **Read-Only Data Sources** | MySQL, PostgreSQL, SQL Server, SQLite, ClickHouse, MongoDB, Redis, REST / Swagger API |
| **Messaging Channels** | Lark (Feishu), Slack, WeCom, DingTalk, QQ, WeChat, Telegram, Discord, WhatsApp |
| **Model Ecosystem** | Chat LLMs, Decision Models (JEV), Forecasting Models, OpenAI / DeepSeek / Anthropic-compatible cloud or private on-prem endpoints |
| **Deployment Modes** | Desktop App (macOS / Windows / Linux), Docker Compose On-Premises Server (`linux/amd64` & `linux/arm64`) |

---

## Quick Start

Choose the installation mode that fits your scenario (see [System Requirements](https://docs.archersmart.ai/installation/requirements/) and the [Quick Start Guide](https://docs.archersmart.ai/quickstart/)):

| Aspect | Desktop App (Individual / Client) | Docker Server (Team Web Edition) |
| --- | --- | --- |
| **Best for** | Individual local use, or connecting to an existing team Archer server | 24/7 shared team workspaces with centralized users, RBAC, and channels |
| **Database** | Built-in, zero setup | Bundled PostgreSQL 16 (or connect your existing PostgreSQL 16+) |
| **Requirements** | macOS (`arm64` / `x64`), Windows (`x64`), or Linux (`AppImage`) | Linux (`x86_64` / `arm64`), Docker + Compose v2, **≥ 4 vCPU, 8 GB RAM, 200 GB local/block disk** |

### Option 1: Desktop App

Download the latest installer from [Releases](https://github.com/archersmart/release/releases) (full walkthrough: [Desktop Installation Guide](https://docs.archersmart.ai/installation/desktop/)):

| OS | Package | Availability | Install Steps |
| --- | --- | --- | --- |
| macOS (Apple Silicon) | `.dmg` (`arm64`) | **Available by default** | Open the `.dmg`, drag **Archer** into Applications, and launch. |
| macOS (Intel) | `.dmg` (`x64`) | On-demand builds | Open the `.dmg`, drag **Archer** into Applications, and launch. |
| Windows | `.exe` (`x64`) | On-demand builds | Run the setup wizard. |
| Linux | `.AppImage` (`x64`) | On-demand builds | Run `chmod +x Archer-*.AppImage` and launch. |

After launching, start working locally right away—or click **Connect to another server** on the welcome screen to sign in to your team's Archer server.

### Option 2: Docker Server (Team Edition)

> Make sure your Linux host has standard Docker Engine and **Docker Compose v2** (`docker compose version`; Rootless Docker is not supported) and uses local or cloud block storage rather than NFS for persistent volumes. Full details: [Docker Deployment Guide](https://docs.archersmart.ai/installation/docker/).

#### 1. Clone the deployment manifests

```sh
git clone https://github.com/archersmart/release.git
cd release/docker
```

#### 2. Configure the database password

```sh
cp .env.example .env
openssl rand -hex 24
```

Paste the generated secret into `ARCHER_DB_PASSWORD=` in `.env`.

#### 3. Start Archer + bundled PostgreSQL 16 and verify readiness

```sh
docker compose up -d
curl -fsS http://127.0.0.1:17888/api/readyz
```

Wait ~20 seconds until `/api/readyz` returns `ok`.

#### 4. Retrieve the initial `admin` password and sign in

```sh
docker compose exec archer docker-entrypoint.sh agentd bootstrap-password
```

Open `http://127.0.0.1:17888` in your browser, sign in as `admin`, and change the password immediately.

> **Production volume protection:** After the first startup creates `archer_archer-data` and `archer_postgres-data`, uncomment `ARCHER_DATA_VOLUME_EXTERNAL=true` and `ARCHER_POSTGRES_VOLUME_EXTERNAL=true` in `.env` so an accidental `docker compose down -v` can never delete your data. See [Backup & Recovery](https://docs.archersmart.ai/installation/backup-and-recovery/) to back up `storage_dek` and `.env` offline alongside your database backups.

<details>
<summary><strong>Advanced Docker Topologies (External PostgreSQL · Built-in HTTPS · Offline Import · Custom Image)</strong></summary>

- **External PostgreSQL 16+:** Set `ARCHERSMART_DATABASE_URL` in `.env` (connect directly or via a session-mode pooler; transaction-mode pooling is unsupported), then start with:
  ```sh
  docker compose -f docker-compose.external-db.yml up -d
  ```
- **Built-in Caddy HTTPS Reverse Proxy** ([HTTPS & Reverse Proxy Guide](https://docs.archersmart.ai/installation/https-and-proxy/)): Copy `Caddyfile.example` to `Caddyfile`, place `tls/server.crt` and `tls/server.key`, set `ARCHERSMART_TRUSTED_HTTP_HOSTS` in `.env`, then run:
  ```sh
  # With bundled PostgreSQL
  docker compose -f docker-compose.yml -f docker-compose.tls.yml up -d

  # With external PostgreSQL
  docker compose -f docker-compose.external-db.yml -f docker-compose.tls.yml up -d
  ```
- **Host Project Terminals (Optional):** Start the host terminal runner and add `-f docker-compose.terminal.yml`.
- **Custom Enterprise Image (Corporate Root CA / Extra Packages):** Extend the official prebuilt image using [docker/custom/Dockerfile.example](docker/custom/Dockerfile.example) (see [docker/custom/README.md](docker/custom/README.md)) and set `ARCHER_IMAGE` in `.env`.
- **Offline / Air-Gapped Image Import:**
  ```sh
  # On a connected machine (choose linux/amd64 or linux/arm64):
  docker pull --platform linux/amd64 docker.io/archersmart/archer:latest
  docker pull --platform linux/amd64 postgres:16
  docker save -o archer-images.tar docker.io/archersmart/archer:latest postgres:16

  # Transfer archer-images.tar + release/ to the air-gapped host:
  docker load -i archer-images.tar
  cd release/docker && docker compose up -d
  ```

</details>

### Option 3: Standalone `archer` CLI

Every release includes standalone `archer` CLI archives (`darwin-arm64`, `linux-amd64`, `linux-arm64`, plus `darwin-x64` when Intel macOS builds are enabled) and `checksums.txt`:

```sh
# Replace TAG, VERSION, and TARGET (e.g. darwin-arm64, linux-amd64, linux-arm64)
curl -fsSLO "https://github.com/archersmart/release/releases/download/${TAG}/archer-${VERSION}-${TARGET}.tar.gz"
curl -fsSLO "https://github.com/archersmart/release/releases/download/${TAG}/checksums.txt"

# Verify SHA-256 (macOS: shasum -a 256; Linux: sha256sum)
shasum -a 256 -c checksums.txt --ignore-missing

tar -xzf "archer-${VERSION}-${TARGET}.tar.gz"
./archer --version
```

---

## Upgrading Archer

### Desktop App Updates

- **In-App Updates** ([Desktop Upgrade Guide](https://docs.archersmart.ai/upgrade/desktop/)): Open **Settings → About** or click **Check for Updates** in the sidebar. Archer fetches signed release metadata from `https://updates.archersmart.ai`, verifies the Ed25519 signature and artifact SHA-256 automatically, and updates in place or hands off the verified installer.
- **Enterprise Intranet Mirrors:** Air-gapped networks can host the static manifest, `.sig`, YAML, and installer files on any internal HTTPS server and configure the mirror URL in update policy settings. See [SECURITY.md](SECURITY.md) for the pinned Ed25519 public key and offline verification steps.

### Docker Server Upgrades (7-Step Atomic Host Flow)

For signed development builds, see [optional main updates](docker/systemd/README.md). Automatic switching is off by default.

Server upgrades run on the Docker host with preflight checks, online image pull & `sha256` digest verification, graceful task draining, pre-upgrade DB/DEK/`.env` snapshots, health gating (`/health` & `/api/version`), and automatic rollback on failure (full guide: [Docker Upgrade Guide](https://docs.archersmart.ai/upgrade/docker/)):

```sh
cd release/docker

# 1. Read-only preflight check (no container restart, no file changes)
archer server upgrade --target-version 0.3.0 --dry-run

# 2. Execute upgrade with the published image and sha256 digest from Releases
archer server upgrade \
  --target-version 0.3.0 \
  --image docker.io/archersmart/archer:0.3.0 \
  --digest sha256:YOUR_IMAGE_DIGEST \
  --compose-file ./docker-compose.yml \
  --env-file ./.env
```

Without the `archer` CLI installed on the host, run the bundled script directly:

```sh
cd release/docker
bash ../scripts/container/upgrade.sh \
  --target-version 0.3.0 \
  --image docker.io/archersmart/archer:0.3.0 \
  --digest sha256:YOUR_IMAGE_DIGEST \
  --compose-file ./docker-compose.yml \
  --env-file ./.env
```

> If `ARCHERSMART_STORAGE_DEK` is not set in `.env` and you use the default volume `archer_archer-data`, export `ARCHER_DATA_VOLUME=archer_archer-data` before upgrading (or pass `--data-dir` for bind-mounted storage).

---

## Documentation & Support

- **Full User Documentation:** [https://docs.archersmart.ai](https://docs.archersmart.ai/)
- **Release Notes:** [https://docs.archersmart.ai/release-notes/](https://docs.archersmart.ai/release-notes/) · [GitHub Releases](https://github.com/archersmart/release/releases)
- **Troubleshooting & FAQ:** [Troubleshooting](https://docs.archersmart.ai/troubleshooting/) · [FAQ](https://docs.archersmart.ai/faq/)
- **Bug Reports & Feature Requests:** [GitHub Issues](https://github.com/archersmart/release/issues) · [SUPPORT.md](SUPPORT.md)
- **Security & Integrity Verification:** [SECURITY.md](SECURITY.md)

## License

Deployment manifests, configuration templates, and helper scripts in this repository are licensed under the [Apache License 2.0](LICENSE). Prebuilt Archer desktop installers, CLI binaries, and container images distributed via GitHub Releases and Docker Hub are governed by the Archer product license terms.
