# Customizing the Official Archer Container Image / 基于官方镜像二次定制

The `docker/docker-compose*.yml` files in this repository pull prebuilt multi-arch images from `docker.io/archersmart/archer` and intentionally contain no source `Dockerfile`.

If your enterprise environment needs additions on top of the official image — such as trusting an internal Root CA certificate, installing extra Debian utilities, or adding Python packages to `/opt/archer/venv` — extend the prebuilt image in 3 steps without modifying the synced Compose files:

如果企业内网需要在官方预构建镜像基础上额外注入**企业根证书（Root CA）**、系统工具或 Python 依赖包，可按以下 3 步基于官方镜像扩展，无需修改本仓库的 `docker-compose*.yml`：

## 1. Copy the template / 复制模板

```sh
cd docker/custom
cp Dockerfile.example Dockerfile
```

Edit `Dockerfile` (gitignored) to uncomment the sections you need (for example copying `corp-root-ca.crt` and running `update-ca-certificates`). Keep the final `USER archer` instruction intact so the non-root entrypoint and sandbox continue to work.

编辑 `Dockerfile`（已被 `.gitignore` 忽略），按需取消对应步骤的注释。请保留末尾的 `USER archer`，确保非 root 运行时与沙箱权限正常。

## 2. Build your custom image / 构建自定义镜像

Pin a concrete `ARCHER_VERSION` matching the target release tag:

```sh
docker build \
  --build-arg ARCHER_VERSION=0.3.0 \
  -t my-registry.internal/archer:0.3.0-custom \
  .
```

## 3. Point `.env` to your image / 在 `.env` 中指定镜像

Set `ARCHER_IMAGE` in `docker/.env`:

```env
ARCHER_IMAGE=my-registry.internal/archer:0.3.0-custom
```

Then start or recreate with any supported topology (`docker-compose.yml`, `docker-compose.external-db.yml`, `docker-compose.tls.yml`, `docker-compose.terminal.yml`):

```sh
cd ..
docker compose up -d
```

When upgrading later, rebuild from the new `ARCHER_VERSION`, push to your private registry, and pass the new `--image` and `--digest` to `archer server upgrade` or `scripts/container/upgrade.sh`.
