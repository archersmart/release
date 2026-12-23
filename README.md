# Archer Release & Deployment

**简体中文** · [English](README.en.md)

本仓库是 **Archer 工业 AI 平台** 的统一公开分发仓库（Public Release Repository），与私有源码仓库分离，供用户、运维人员与客户端直接访问。本仓库提供：

- **桌面端安装包与独立 CLI 发布**：在 [GitHub Releases](https://github.com/archersmart/release/releases) 获取官方桌面客户端、独立 `archer` CLI 压缩包与 `checksums.txt`。
- **Docker Compose 生产部署清单**：内置 PostgreSQL 16、外部 PostgreSQL 16+、Caddy HTTPS 反向代理及可选宿主机终端配置（由主仓发版流程自动同步，面向预构建多架构镜像）。
- **Docker 服务端宿主机升级脚本**：7 步原子升级流程，支持在线拉取与 digest 校验、优雅排空运行中任务、升级前快照及失败自动回滚。
- **二次定制镜像示例**：`docker/custom/` 提供基于官方镜像扩展企业 Root CA 证书或额外依赖的模板。

---

## 桌面端下载（个人体验 / 连接团队服务端）

前往 [Archer Releases](https://github.com/archersmart/release/releases) 下载对应版本（Stable 正式版 `v*` 或 Nightly 每日预览版 `nightly-*`，Nightly 自动滚动保留最新 7 版）：

| 操作系统 | 架构 / 格式 | 发布状态 | 安装说明 |
| --- | --- | --- | --- |
| macOS (Apple Silicon) | `arm64` / `.dmg` | **默认自动发布** | 双击 `.dmg` 拖入「应用程序」即可使用（首次启动无额外数据库依赖）。 |
| macOS (Intel) | `x64` / `.dmg` | 按需构建 | 与 Apple Silicon 相同安装方式。 |
| Windows | `x64` / `.exe` | 按需构建 | 运行安装向导完成安装。 |
| Linux | `x64` / `.AppImage` | 按需构建 | 赋予执行权限 `chmod +x Archer-*.AppImage` 后启动。 |

安装后可选择**本机直接使用**，或在欢迎页点击「连接其他服务器」接入团队部署的 Archer 服务端。

---

## 独立 `archer` CLI 下载与校验

每次发布均在 [GitHub Releases](https://github.com/archersmart/release/releases) 附带独立 `archer` CLI 压缩包及 `checksums.txt`（默认产出 `darwin-arm64`、`linux-amd64`、`linux-arm64`；开启 Intel macOS 打包时同步产出 `darwin-x64`）：

```sh
# 示例：下载并校验 macOS Apple Silicon 或 Linux 独立 CLI（将 TAG / VERSION / TARGET 替换为实际发布值）
curl -fsSLO "https://github.com/archersmart/release/releases/download/${TAG}/archer-${VERSION}-${TARGET}.tar.gz"
curl -fsSLO "https://github.com/archersmart/release/releases/download/${TAG}/checksums.txt"

# 校验 SHA-256（macOS 用 shasum -a 256，Linux 用 sha256sum）
shasum -a 256 -c checksums.txt --ignore-missing

# 解压并验证版本
tar -xzf "archer-${VERSION}-${TARGET}.tar.gz"
./archer --version
```

---

## 更新渠道与完整性验签

- **官方更新源**：`https://updates.archersmart.ai` 提供签名发布清单（`stable-manifest.json` / `nightly-manifest.json`）与对应 `.sig` 签名文件；安装包下载经由 HTTP 302 重定向至本仓库的 GitHub Releases。
- **签名校验**：桌面端与服务端均使用内置 Ed25519 公钥对发布清单原始字节验签，并对下载文件校验 SHA-256。手动验签命令与固定公钥指纹见 [SECURITY.md](SECURITY.md)。
- **企业内网镜像**：企业内网环境无需部署更新服务，只需将发布清单、`.sig`、YAML 与安装包同步至内部静态 HTTPS 服务器并在更新策略中指定镜像地址即可。

---

## Docker 服务端快速部署（团队版）

### 环境要求

- **操作系统**：Linux（`linux/amd64` 或 `linux/arm64`）
- **容器运行时**：标准版 Docker Engine 与 **Docker Compose v2**（暂不支持 Rootless 模式）
- **最小配置**：**4 核 CPU、8 GB 内存、200 GB 可用本地/云盘空间**（请勿将数据卷挂载在 NFS 等网络共享盘上）

### 默认部署（自带 PostgreSQL 16，推荐）

1. 克隆本仓库并进入部署目录：

```sh
git clone https://github.com/archersmart/release.git
cd release/docker
```

2. 复制配置模板并生成随机数据库密码：

```sh
cp .env.example .env
openssl rand -hex 24
```

将生成的密码填入 `.env` 中的 `ARCHER_DB_PASSWORD=`。

3. 启动服务并验证就绪状态（约等待 20 秒，返回 `ok` 即启动成功）：

```sh
docker compose up -d
curl -fsS http://127.0.0.1:17888/api/readyz
```

4. 获取内置管理员 `admin` 的初始密码，随后在浏览器访问 `http://127.0.0.1:17888` 登录并修改密码：

```sh
docker compose exec archer docker-entrypoint.sh agentd bootstrap-password
```

> **生产数据卷防误删提示**：首次启动创建数据卷后，建议取消 `.env` 中 `ARCHER_DATA_VOLUME_EXTERNAL=true` 和 `ARCHER_POSTGRES_VOLUME_EXTERNAL=true` 的注释，防止误执行 `docker compose down -v` 清空数据；同时请将 `storage_dek` 与 `.env` 随数据库备份一起离线妥善保管。

### 可选部署拓扑

- **接入已有外部 PostgreSQL 16+**：在 `.env` 中配置 `ARCHERSMART_DATABASE_URL`（直连或会话模式连接池，勿使用事务模式），然后启动：

```sh
docker compose -f docker-compose.external-db.yml up -d
```

- **启用内置 Caddy HTTPS 反向代理**：复制 `Caddyfile.example` 为 `Caddyfile`，放置证书 `tls/server.crt` 与 `tls/server.key`，在 `.env` 中设置 `ARCHERSMART_TRUSTED_HTTP_HOSTS`，再执行：

```sh
# 搭配内置 PostgreSQL
docker compose -f docker-compose.yml -f docker-compose.tls.yml up -d

# 搭配外部 PostgreSQL
docker compose -f docker-compose.external-db.yml -f docker-compose.tls.yml up -d
```

- **启用宿主机项目终端（可选）**：启动宿主机终端执行器后叠加 `-f docker-compose.terminal.yml`。
- **企业二次定制镜像（可选）**：如需注入企业 Root CA 证书或额外依赖包，请使用 [docker/custom/Dockerfile.example](docker/custom/Dockerfile.example)（详见 [docker/custom/README.md](docker/custom/README.md)），构建后通过 `.env` 中的 `ARCHER_IMAGE` 指定即可。

### 离线服务器导入镜像（无外网环境）

1. 在可联网环境拉取并导出镜像（按目标架构选择 `linux/amd64` 或 `linux/arm64`）：

```sh
docker pull --platform linux/amd64 docker.io/archersmart/archer:latest
docker pull --platform linux/amd64 postgres:16
docker save -o archer-images.tar docker.io/archersmart/archer:latest postgres:16
```

2. 将 `archer-images.tar` 与本仓库 `release/` 目录拷贝至离线服务器并导入：

```sh
docker load -i archer-images.tar
cd release/docker && docker compose up -d
```

---

## Docker 服务端升级（宿主机执行）

服务端采用宿主机执行的 **7 步原子升级机制**（预检 → 在线拉取与 `sha256` digest 校验 → 优雅排空活跃任务 → 数据库/DEK/`.env` 快照 → 原子更新 `.env` 并重建 → `/health` 与 `/api/version` 验活 → 失败自动回滚）。

1. 先在 `release/docker/` 目录下运行预检（只读，不停止容器、不修改文件）：

```sh
cd release/docker

archer server upgrade \
  --target-version 0.3.0 \
  --dry-run
```

2. 预检通过后执行正式升级（替换为 [Releases](https://github.com/archersmart/release/releases) 公布的目标版本号、镜像地址与 `sha256` digest）：

```sh
cd release/docker

archer server upgrade \
  --target-version 0.3.0 \
  --image docker.io/archersmart/archer:0.3.0 \
  --digest sha256:YOUR_IMAGE_DIGEST \
  --compose-file ./docker-compose.yml \
  --env-file ./.env
```

如宿主机未安装 `archer` CLI，可直接调用本仓库自带脚本：

```sh
cd release/docker

bash ../scripts/container/upgrade.sh \
  --target-version 0.3.0 \
  --image docker.io/archersmart/archer:0.3.0 \
  --digest sha256:YOUR_IMAGE_DIGEST \
  --compose-file ./docker-compose.yml \
  --env-file ./.env
```

> 若未在 `.env` 中显式设置 `ARCHERSMART_STORAGE_DEK`，且使用默认 `COMPOSE_PROJECT_NAME=archer` 创建的数据卷 `archer_archer-data`，执行升级前请先设置 `export ARCHER_DATA_VOLUME=archer_archer-data`（或使用 `--data-dir` 指定宿主机目录）。

当前**暂未支持** `docker compose --profile upgrader` 一键升级 sidecar、在浏览器点击后自动操作 Docker 宿主机，以及无人值守自动升级。

---

## 目录结构

```text
.
├── README.md                          # 简体中文说明
├── README.en.md                       # English README
├── LICENSE                            # Apache-2.0 许可证（适用于部署清单与脚本）
├── SECURITY.md                        # 安全漏洞上报、Ed25519 公钥与校验说明
├── SUPPORT.md                         # 支持与反馈指引
├── docker/
│   ├── .env.example                   # 环境变量配置模板（复制为 .env）
│   ├── docker-compose.base.yml        # 共享 Archer 容器定义（勿直接运行）
│   ├── docker-compose.yml             # 默认生产配置（Archer + PostgreSQL 16）
│   ├── docker-compose.external-db.yml # 外部 PostgreSQL 16+ 配置
│   ├── docker-compose.tls.yml         # Caddy HTTPS 反向代理叠加配置
│   ├── docker-compose.terminal.yml    # 宿主机终端执行器叠加配置
│   ├── Caddyfile.example              # Caddy 配置模板（复制为 Caddyfile）
│   └── custom/                        # 基于官方镜像二次定制示例（企业 CA / 扩展包）
│       ├── Dockerfile.example
│       └── README.md
└── scripts/
    └── container/
        └── upgrade.sh                 # Docker Compose 7 步原子升级脚本
```

## 许可说明与相关链接

- **许可边界**：本仓库中的部署模板、配置文件与脚本按 [Apache-2.0](LICENSE) 开源；通过 GitHub Releases 分发的 Archer 二进制安装包与 Docker Hub 容器镜像适用 Archer 产品许可协议。
- **版本发布与安装包**：[https://github.com/archersmart/release/releases](https://github.com/archersmart/release/releases)
- **完整用户文档**：[https://github.com/archersmart/archer-docs](https://github.com/archersmart/archer-docs)
- **安全与问题反馈**：[SECURITY.md](SECURITY.md) · [SUPPORT.md](SUPPORT.md)
