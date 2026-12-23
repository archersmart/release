# Archer Release & Deployment

[简体中文](README.md) · **English**

This repository is the unified public distribution hub (**Public Release Repository**) for the **Archer Industrial AI Platform**, separated from the private source repository so users, operators, and clients can download verified artifacts without authentication. It provides:

- **Desktop Installers & Standalone CLI Releases**: Download official desktop installers, standalone `archer` CLI archives, and `checksums.txt` from [GitHub Releases](https://github.com/archersmart/release/releases).
- **Docker Compose Production Manifests**: Prebuilt-image topologies with bundled PostgreSQL 16, external PostgreSQL 16+, optional Caddy HTTPS reverse proxy, and optional host project terminals (automatically synced from the Archer release pipeline).
- **Host-Executed Server Upgrade Script**: A 7-step atomic upgrade workflow with online image pull & digest verification, graceful run draining, pre-upgrade snapshots, and automatic rollback.
- **Custom Image Extension Template**: `docker/custom/` demonstrates layering corporate Root CA certificates or extra packages on top of the official prebuilt image.

---

## Desktop Downloads (Local Use / Connecting to a Team Server)

Download the latest Stable (`v*`) or Nightly (`nightly-*`, rolling retention of the latest 7 builds) package from [Archer Releases](https://github.com/archersmart/release/releases):

| OS | Arch / Format | Availability | Install |
| --- | --- | --- | --- |
| macOS (Apple Silicon) | `arm64` / `.dmg` | **Published by default** | Open the `.dmg` and drag Archer into Applications (no external database needed). |
| macOS (Intel) | `x64` / `.dmg` | On-demand | Open the `.dmg` and drag Archer into Applications. |
| Windows | `x64` / `.exe` | On-demand | Run the installer wizard. |
| Linux | `x64` / `.AppImage` | On-demand | Run `chmod +x Archer-*.AppImage` and launch. |

Use Archer locally out of the box, or click **Connect to another server** on the welcome screen to sign in to a team Archer server.

---

## Standalone `archer` CLI Download & Verification

Each release publishes standalone `archer` CLI `.tar.gz` archives alongside `checksums.txt` (`darwin-arm64`, `linux-amd64`, and `linux-arm64` by default; `darwin-x64` is included whenever Intel macOS packaging is enabled):

```sh
# Replace TAG, VERSION, and TARGET (e.g. darwin-arm64, linux-amd64, linux-arm64)
curl -fsSLO "https://github.com/archersmart/release/releases/download/${TAG}/archer-${VERSION}-${TARGET}.tar.gz"
curl -fsSLO "https://github.com/archersmart/release/releases/download/${TAG}/checksums.txt"

# Verify SHA-256 (macOS: shasum -a 256; Linux: sha256sum)
shasum -a 256 -c checksums.txt --ignore-missing

# Extract and verify binary version
tar -xzf "archer-${VERSION}-${TARGET}.tar.gz"
./archer --version
```

---

## Update Feeds & Integrity Verification

- **Official Update Service**: `https://updates.archersmart.ai` serves signed release manifests (`stable-manifest.json` / `nightly-manifest.json`) and `.sig` files; installer downloads redirect (`HTTP 302`) to GitHub Releases in this repository.
- **Cryptographic Verification**: Both desktop and server updaters verify raw UTF-8 manifest bytes with a pinned Ed25519 public key and validate artifact SHA-256 digests before installation. See [SECURITY.md](SECURITY.md) for the pinned public key and offline verification commands.
- **Enterprise Intranet Mirrors**: Air-gapped deployments do not need the update service; host the static manifest, `.sig`, YAML, and release files on any internal HTTPS server and point your update policy to it.

---

## Docker Server Quick Start (Team Edition)

### Requirements

- **OS**: Linux (`linux/amd64` or `linux/arm64`)
- **Container runtime**: Standard Docker Engine with **Docker Compose v2** (Rootless mode is not supported)
- **Minimum hardware**: **4 vCPU, 8 GB RAM, 200 GB available local or cloud block storage** (do not place data volumes on NFS or network file shares)

### Default Deployment (Bundled PostgreSQL 16, Recommended)

1. Clone this repository and enter the Docker directory:

```sh
git clone https://github.com/archersmart/release.git
cd release/docker
```

2. Create `.env` from the template and generate a strong database password:

```sh
cp .env.example .env
openssl rand -hex 24
```

Set `ARCHER_DB_PASSWORD=` in `.env` to the generated value.

3. Start the stack and wait ~20 seconds until `/api/readyz` returns `ok`:

```sh
docker compose up -d
curl -fsS http://127.0.0.1:17888/api/readyz
```

4. Retrieve the initial password for the built-in `admin` account, then open `http://127.0.0.1:17888` to sign in and change the password:

```sh
docker compose exec archer docker-entrypoint.sh agentd bootstrap-password
```

> **Production volume protection**: After the first boot creates the volumes, uncomment `ARCHER_DATA_VOLUME_EXTERNAL=true` and `ARCHER_POSTGRES_VOLUME_EXTERNAL=true` in `.env` so `docker compose down -v` can never wipe your data. Back up `storage_dek` and `.env` offline alongside your PostgreSQL backups.

### Optional Topologies

- **External PostgreSQL 16+**: Set `ARCHERSMART_DATABASE_URL` in `.env` (connect directly or via a session-mode pooler; transaction-mode pooling is unsupported) and start with:

```sh
docker compose -f docker-compose.external-db.yml up -d
```

- **Built-in Caddy HTTPS Reverse Proxy**: Copy `Caddyfile.example` to `Caddyfile`, place `tls/server.crt` and `tls/server.key`, set `ARCHERSMART_TRUSTED_HTTP_HOSTS` in `.env`, then run:

```sh
# With bundled PostgreSQL
docker compose -f docker-compose.yml -f docker-compose.tls.yml up -d

# With external PostgreSQL
docker compose -f docker-compose.external-db.yml -f docker-compose.tls.yml up -d
```

- **Host Project Terminals (optional)**: Start the host terminal runner and add `-f docker-compose.terminal.yml`.
- **Custom Enterprise Image (optional)**: To inject an internal Root CA certificate or additional packages on top of the official image, see [docker/custom/Dockerfile.example](docker/custom/Dockerfile.example) and [docker/custom/README.md](docker/custom/README.md), then set `ARCHER_IMAGE` in `.env`.

### Offline / Air-Gapped Image Import

1. On a machine with internet access, pull and export the images for your target architecture (`linux/amd64` or `linux/arm64`):

```sh
docker pull --platform linux/amd64 docker.io/archersmart/archer:latest
docker pull --platform linux/amd64 postgres:16
docker save -o archer-images.tar docker.io/archersmart/archer:latest postgres:16
```

2. Transfer `archer-images.tar` and this `release/` directory to the offline server and load them:

```sh
docker load -i archer-images.tar
cd release/docker && docker compose up -d
```

---

## Docker Server Upgrade (Host-Executed)

Server upgrades run on the Docker host via a **7-step atomic flow** (preflight → online pull & `sha256` digest check → graceful drain → DB/DEK/`.env` snapshot → atomic `.env` update & recreate → `/health` & `/api/version` gate → automatic rollback on failure).

1. Run a read-only preflight check from `release/docker/`:

```sh
cd release/docker

archer server upgrade \
  --target-version 0.3.0 \
  --dry-run
```

2. Execute the upgrade using the target version, image reference, and `sha256` digest published on [Releases](https://github.com/archersmart/release/releases):

```sh
cd release/docker

archer server upgrade \
  --target-version 0.3.0 \
  --image docker.io/archersmart/archer:0.3.0 \
  --digest sha256:YOUR_IMAGE_DIGEST \
  --compose-file ./docker-compose.yml \
  --env-file ./.env
```

If the `archer` CLI is not installed on the host, invoke the bundled script directly:

```sh
cd release/docker

bash ../scripts/container/upgrade.sh \
  --target-version 0.3.0 \
  --image docker.io/archersmart/archer:0.3.0 \
  --digest sha256:YOUR_IMAGE_DIGEST \
  --compose-file ./docker-compose.yml \
  --env-file ./.env
```

> If `ARCHERSMART_STORAGE_DEK` is not set in `.env` and you use the default `COMPOSE_PROJECT_NAME=archer` volume (`archer_archer-data`), run `export ARCHER_DATA_VOLUME=archer_archer-data` before upgrading (or pass `--data-dir` for bind-mounted host storage).

Not currently supported: `docker compose --profile upgrader` sidecar, browser-triggered Docker host actions, and unattended automatic upgrades.

---

## Repository Layout

```text
.
├── README.md                          # Simplified Chinese README
├── README.en.md                       # English README
├── LICENSE                            # Apache-2.0 License (deployment manifests & scripts)
├── SECURITY.md                        # Vulnerability reporting, Ed25519 key & verification
├── SUPPORT.md                         # Support and issue reporting guide
├── docker/
│   ├── .env.example                   # Environment template (copy to .env)
│   ├── docker-compose.base.yml        # Shared Archer service definition (do not run directly)
│   ├── docker-compose.yml             # Default stack (Archer + bundled PostgreSQL 16)
│   ├── docker-compose.external-db.yml # External PostgreSQL 16+ stack
│   ├── docker-compose.tls.yml         # Optional Caddy HTTPS reverse proxy overlay
│   ├── docker-compose.terminal.yml    # Optional host terminal runner overlay
│   ├── Caddyfile.example              # Caddy config template (copy to Caddyfile)
│   └── custom/                        # Optional enterprise image extension example
│       ├── Dockerfile.example
│       └── README.md
└── scripts/
    └── container/
        └── upgrade.sh                 # 7-step atomic Docker Compose upgrade script
```

## Licensing & Links

- **License Boundary**: Deployment manifests, templates, and scripts in this repository are licensed under [Apache-2.0](LICENSE). Compiled Archer installers, standalone CLI binaries, and Docker container images distributed via GitHub Releases and Docker Hub are governed by the Archer product license terms.
- **Releases & Installers**: [https://github.com/archersmart/release/releases](https://github.com/archersmart/release/releases)
- **User Documentation**: [https://github.com/archersmart/archer-docs](https://github.com/archersmart/archer-docs)
- **Security & Support**: [SECURITY.md](SECURITY.md) · [SUPPORT.md](SUPPORT.md)
