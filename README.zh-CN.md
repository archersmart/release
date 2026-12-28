<p align="center">
  <img src="./assets/archer-icon.png" alt="Archer" width="84" />
</p>

<h1 align="center">Archer</h1>

<p align="center">
  <strong>面向制造企业的工业 AI 平台——让工厂与设备运行更简单、更智能</strong>
</p>

<p align="center">
  <a href="https://github.com/archersmart/release/actions/workflows/validate.yaml"><img src="https://github.com/archersmart/release/actions/workflows/validate.yaml/badge.svg" alt="Validate Release Kit" /></a>
  <a href="https://github.com/archersmart/release/releases"><img src="https://img.shields.io/github/v/release/archersmart/release?label=release" alt="Releases" /></a>
  <a href="https://github.com/archersmart/release/releases"><img src="https://img.shields.io/github/downloads/archersmart/release/total" alt="Downloads" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="License" /></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <strong>简体中文</strong>
</p>

<p align="center">
  <a href="https://docs.archersmart.ai/">完整文档</a> ·
  <a href="https://docs.archersmart.ai/quickstart/">快速开始</a> ·
  <a href="https://docs.archersmart.ai/installation/desktop/">桌面版安装</a> ·
  <a href="https://docs.archersmart.ai/installation/docker/">Docker 部署</a> ·
  <a href="https://docs.archersmart.ai/upgrade/docker/">版本升级</a>
</p>

---

**Archer** 是面向制造企业的工业 AI 平台（工业 AI Harness 底座），将企业业务数据、非结构化工业知识、多模型服务与团队协同统一在同一套治理底座上。它以只读方式接入既有业务数据库与接口，通过语义建模（工业本体）统一可信事实与全厂指标口径，并将设备手册、操作规程与一线经验编译为可溯源的 Wiki 知识库，让研发、计划、供应链、运维与管理团队基于同一套可信事实协同工作。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./assets/architecture-zh-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="./assets/architecture-zh-light.svg" />
  <img alt="Archer 工业 AI 平台三层架构图" src="./assets/architecture-zh-light.svg" />
</picture>

## 核心能力

- **[零改造只读数据接入](https://docs.archersmart.ai/user-guide/data-sources/)**：直连主流 SQL / NoSQL 数据库及 REST / Swagger API，无需搬数或改造既有 ERP / MES / WMS / EAM 系统。底层强制拦截非 `SELECT` 写库请求，按工作区隔离凭据并持续监测连接健康。
- **[语义建模（工业本体）](https://docs.archersmart.ai/user-guide/semantic-modeling/)**：将物理表和业务接口映射为全厂统一的列（维度）、度量与跨表关系，避免不同岗位对同一指标各算各的账。AI 可辅助补齐语义与关联建议，经人工审核后生效并支持免写 SQL 预览核对。
- **[可溯源 Wiki 知识库](https://docs.archersmart.ai/user-guide/wiki/)**：导入 PDF、Office 文档、设备手册、SOP 与公开网页，自动解析并编译为摘要、实体、概念页和知识图谱。在会话中通过 `@Wiki` 检索并附带原文引用，支持将验证有效的回答一键收录回流知识库。
- **[统一项目工作台与受控执行](https://docs.archersmart.ai/user-guide/projects-and-sessions/)**：以「工作区 → 项目 → 会话」分层组织，自动沉淀项目记忆并支持 Skills 技能与附件分析。每次对话均可按风险等级切换权限模式（只读 / 工作区写入 / 完全访问），关键写入需人工审批并完整留存执行轨迹。
- **[全渠道消息集成](https://docs.archersmart.ai/user-guide/channels/)与[自动化推送](https://docs.archersmart.ai/user-guide/automation/)**：支持接入飞书、企业微信、钉钉、Slack、微信、QQ、Telegram、Discord、WhatsApp 等主流消息平台；可用自然语言编写定时自动化任务，按班次或周度自动整理交接班、产线异常并推送到群机器人。
- **[主权可控与多工作区治理](https://docs.archersmart.ai/user-guide/access/)**：支持个人桌面端本地使用与 Docker 纯内网私有部署，数据与知识资产留存企业内部。内置多工作区租户隔离、角色权限（RBAC）、审计日志与模型中立接入。

<details>
<summary><strong>产品界面预览（语义关系图谱 · 项目工作台）</strong></summary>

<p><strong>语义模型关系图谱（工业本体）</strong> — 直观区分「已生效」跨表关联与 AI 发现的「待确认建议」，经审核后分配给各业务工作台：</p>
<img src="./assets/semantic-relation-graph.png" alt="语义模型关系图谱视图" />

<p><strong>统一项目工作台与受控执行</strong> — 结构化整理交接班记录，完整呈现权限模式、耗时、工具调用与 Token 用量：</p>
<img src="./assets/workbench-chat.png" alt="Archer 项目工作台与会话回复界面" />

</details>

## 行业工作台

在通用项目工作台之外，Archer 内置面向制造核心业务环节的行业工作台。各工作台共享底层的数据接入、语义模型与 Wiki 知识库，按工作区与权限按需分配，避免重复建设信息孤岛：

| 行业工作台 | 核心场景 |
| --- | --- |
| **智能研发** | 面向图纸资料理解、工艺规范检索与研发协同，结合 Wiki 知识库沉淀设计经验。 |
| **APS 协同** | 结合业务数据源与语义模型，辅助生产排程问询、产能核验与工单交期协同。 |
| **智能供应链** | 围绕库存状态、物料齐套与采购异常开展跨部门数据核对与协同分析。 |
| **智能销售** | 面向经营分析、订单跟进与客户资料协同，确保产销双方使用同一套指标口径。 |
| **设备管理** | 关联设备台账、运行记录与运维手册，支持故障排查溯源与班次巡检协同。 |
| **预测模型** | 接入专用预测模型能力，在统一业务数据口径下开展趋势与需求预测分析。 |

## 支持的生态与集成

| 维度 | 兼容范围 |
| --- | --- |
| **业务数据源（只读直连）** | MySQL、PostgreSQL、SQL Server、SQLite、ClickHouse、MongoDB、Redis、REST / Swagger API |
| **消息渠道集成** | 飞书、Slack、企业微信、钉钉、QQ、微信、Telegram、Discord、WhatsApp |
| **模型生态（模型中立）** | 对话模型（LLM）、决策模型（JEV）、预测模型，兼容 OpenAI / DeepSeek / Anthropic 协议的公有云或私有化模型服务 |
| **部署形态** | 桌面版（macOS / Windows / Linux）、Docker Compose 私有部署（`linux/amd64` 与 `linux/arm64`） |

---

## 快速开始

根据使用场景选择安装方式（详见[安装与环境要求](https://docs.archersmart.ai/installation/requirements/)及[快速开始指南](https://docs.archersmart.ai/quickstart/)）：

| 对比项 | 桌面版（个人本机 / 连接团队服务端） | Docker 服务端（团队网页版） |
| --- | --- | --- |
| **适合谁** | 个人本机使用，或作为客户端连接团队已部署的服务端 | 团队多人共用、24 小时在线、集中管理账号与权限 |
| **数据库** | 内置零配置，打开即用 | 自带 PostgreSQL 16，也支持接入公司已有 PostgreSQL 16+ |
| **环境要求** | macOS（`arm64` / `x64`）、Windows（`x64`）或 Linux（`AppImage`） | Linux（`x86_64` / `arm64`）、Docker + Compose v2、**≥ 4 核 CPU / 8 GB 内存 / 200 GB 本地或云盘空间** |

### 方式一：桌面版（本机使用或连接服务端）

前往 [Releases](https://github.com/archersmart/release/releases) 下载最新版本安装包（完整步骤见[桌面版安装指南](https://docs.archersmart.ai/installation/desktop/)）：

| 操作系统 | 安装包格式 | 发布状态 | 安装说明 |
| --- | --- | --- | --- |
| macOS（Apple Silicon） | `.dmg`（`arm64`） | **默认自动发布** | 双击打开 `.dmg`，将 **Archer** 拖入「应用程序」即可启动。 |
| macOS（Intel） | `.dmg`（`x64`） | 按需构建 | 双击打开 `.dmg`，将 **Archer** 拖入「应用程序」即可启动。 |
| Windows | `.exe`（`x64`） | 按需构建 | 运行安装向导完成安装。 |
| Linux | `.AppImage`（`x64`） | 按需构建 | 赋予执行权限 `chmod +x Archer-*.AppImage` 后启动。 |

安装后可选择**本机直接使用**，或在欢迎页点击「连接其他服务器」接入团队部署的 Archer 服务端。

### 方式二：Docker 服务端部署（团队网页版）

> 请确认 Linux 服务器已安装标准版 Docker Engine 与 **Docker Compose v2**（`docker compose version`，暂不支持 Rootless 模式），并确保数据卷位于服务器本地硬盘或云盘（勿挂载在 NFS 等网络共享盘上）。完整部署说明见 [Docker 部署文档](https://docs.archersmart.ai/installation/docker/)。

#### 第 1 步：获取部署配置

```sh
git clone https://github.com/archersmart/release.git
cd release/docker
```

#### 第 2 步：配置数据库密码

```sh
cp .env.example .env
openssl rand -hex 24
```

将生成的随机密码填入 `.env` 中的 `ARCHER_DB_PASSWORD=`。

#### 第 3 步：启动 Archer 与内置 PostgreSQL 16 并验证就绪

```sh
docker compose up -d
curl -fsS http://127.0.0.1:17888/api/readyz
```

等待约 20 秒，返回 `ok` 即表示启动成功。

#### 第 4 步：获取初始管理员密码并登录

```sh
docker compose exec archer docker-entrypoint.sh agentd bootstrap-password
```

在浏览器访问 `http://127.0.0.1:17888`，使用 `admin` 和上述初始密码登录并及时修改密码。

> **生产数据卷防误删提示**：首次启动创建 `archer_archer-data` 与 `archer_postgres-data` 后，建议取消 `.env` 中 `ARCHER_DATA_VOLUME_EXTERNAL=true` 和 `ARCHER_POSTGRES_VOLUME_EXTERNAL=true` 的注释，防止误执行 `docker compose down -v` 清空数据；同时请参考[备份与恢复文档](https://docs.archersmart.ai/installation/backup-and-recovery/)将 `storage_dek` 与 `.env` 随数据库备份一起离线保存。

<details>
<summary><strong>进阶部署方案（外部 PostgreSQL · 内置 Caddy HTTPS · 离线导入镜像 · 企业二次定制镜像）</strong></summary>

- **接入已有外部 PostgreSQL 16+**：在 `.env` 中配置 `ARCHERSMART_DATABASE_URL`（直连或会话模式连接池，勿使用事务模式），然后启动：
  ```sh
  docker compose -f docker-compose.external-db.yml up -d
  ```
- **启用内置 Caddy HTTPS 反向代理**（详见 [HTTPS 与反向代理文档](https://docs.archersmart.ai/installation/https-and-proxy/)）：复制 `Caddyfile.example` 为 `Caddyfile`，放置证书 `tls/server.crt` 与 `tls/server.key`，在 `.env` 中设置 `ARCHERSMART_TRUSTED_HTTP_HOSTS`，再执行：
  ```sh
  # 搭配内置 PostgreSQL
  docker compose -f docker-compose.yml -f docker-compose.tls.yml up -d

  # 搭配外部 PostgreSQL
  docker compose -f docker-compose.external-db.yml -f docker-compose.tls.yml up -d
  ```
- **启用宿主机项目终端（可选）**：启动宿主机终端执行器后叠加 `-f docker-compose.terminal.yml`。
- **企业二次定制镜像（注入内网 Root CA / 扩展工具包）**：参考 [docker/custom/Dockerfile.example](docker/custom/Dockerfile.example) 与 [docker/custom/README.md](docker/custom/README.md) 基于官方镜像构建自定义标签，并在 `.env` 中配置 `ARCHER_IMAGE`。
- **无外网服务器离线导入镜像**：
  ```sh
  # 在有网机器拉取并导出（按服务器架构选择 linux/amd64 或 linux/arm64）：
  docker pull --platform linux/amd64 docker.io/archersmart/archer:latest
  docker pull --platform linux/amd64 postgres:16
  docker save -o archer-images.tar docker.io/archersmart/archer:latest postgres:16

  # 将 archer-images.tar 与 release/ 目录拷贝至离线服务器后导入并启动：
  docker load -i archer-images.tar
  cd release/docker && docker compose up -d
  ```

</details>

### 方式三：独立 `archer` CLI

每次发布均附带独立 `archer` CLI 压缩包（默认提供 `darwin-arm64`、`linux-amd64`、`linux-arm64`，按需开启 Intel macOS 时包含 `darwin-x64`）与 `checksums.txt`：

```sh
# 将 TAG / VERSION / TARGET 替换为实际发布值（如 darwin-arm64、linux-amd64、linux-arm64）
curl -fsSLO "https://github.com/archersmart/release/releases/download/${TAG}/archer-${VERSION}-${TARGET}.tar.gz"
curl -fsSLO "https://github.com/archersmart/release/releases/download/${TAG}/checksums.txt"

# 校验 SHA-256（macOS 用 shasum -a 256，Linux 用 sha256sum）
shasum -a 256 -c checksums.txt --ignore-missing

tar -xzf "archer-${VERSION}-${TARGET}.tar.gz"
./archer --version
```

---

## 版本升级

### 桌面版更新

- **应用内检查更新**（详见[桌面版升级文档](https://docs.archersmart.ai/upgrade/desktop/)）：在侧栏点击「检查更新」或前往「设置 → 关于」。客户端自动从 `https://updates.archersmart.ai` 获取签名版本清单，离线完成 Ed25519 签名与安装包 SHA-256 校验，再原地更新或交由系统安装器覆盖安装。
- **企业内网更新镜像**：内网环境可直接用静态 HTTPS 服务器托管发布清单、`.sig`、YAML 与安装包，并在更新策略中指定内网源。内置 Ed25519 公钥与离线验签命令见 [SECURITY.md](SECURITY.md)。

### Docker 服务端升级（7 步原子升级）

如需跟随主线，参阅[可选的主线自动升级](scripts/container/main-cd.md)。自动切换默认关闭。

服务端采用宿主机执行的 7 步原子升级流程（预检 → 在线拉取与 `sha256` digest 校验 → 优雅排空运行中任务 → 数据库/DEK/`.env` 快照 → 原子更新 `.env` 并重建 → `/health` 与 `/api/version` 验活 → 失败自动回滚，详见 [Docker 升级文档](https://docs.archersmart.ai/upgrade/docker/)）：

```sh
cd release/docker

# 1. 只读预检（不停止容器、不修改文件）
archer server upgrade --target-version 0.3.0 --dry-run

# 2. 使用 Releases 公布的目标镜像与 sha256 digest 执行正式升级
archer server upgrade \
  --target-version 0.3.0 \
  --image docker.io/archersmart/archer:0.3.0 \
  --digest sha256:YOUR_IMAGE_DIGEST \
  --compose-file ./docker-compose.yml \
  --env-file ./.env
```

如宿主机未安装 `archer` CLI，可直接运行本仓库自带的升级脚本：

```sh
cd release/docker
bash ../scripts/container/upgrade.sh \
  --target-version 0.3.0 \
  --image docker.io/archersmart/archer:0.3.0 \
  --digest sha256:YOUR_IMAGE_DIGEST \
  --compose-file ./docker-compose.yml \
  --env-file ./.env
```

> 若未在 `.env` 中显式设置 `ARCHERSMART_STORAGE_DEK` 且使用默认数据卷 `archer_archer-data`，执行升级前请先设置 `export ARCHER_DATA_VOLUME=archer_archer-data`（或通过 `--data-dir` 指定宿主机目录）。

---

## 文档、支持与安全

- **完整用户文档**：[https://docs.archersmart.ai](https://docs.archersmart.ai/)
- **版本更新日志**：[发布说明](https://docs.archersmart.ai/release-notes/) · [GitHub Releases](https://github.com/archersmart/release/releases)
- **故障排查与常见问题**：[故障排查](https://docs.archersmart.ai/troubleshooting/) · [FAQ](https://docs.archersmart.ai/faq/)
- **问题反馈与功能建议**：[GitHub Issues](https://github.com/archersmart/release/issues) · [SUPPORT.md](SUPPORT.md)
- **安全漏洞上报与完整性校验**：[SECURITY.md](SECURITY.md)

## 许可说明

本仓库中的部署清单、配置模板与辅助脚本采用 [Apache License 2.0](LICENSE) 开源许可；通过 GitHub Releases 与 Docker Hub 分发的 Archer 桌面安装包、CLI 二进制与容器镜像适用 Archer 产品许可协议。
