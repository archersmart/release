<p align="center">
  <a href="https://www.archersmart.ai/"><img src="./assets/archer-icon.png" alt="Archer 官网" width="96" height="96" /></a>
</p>

<h1 align="center">Archer</h1>

<p align="center">
  <strong>面向制造企业的工业 AI 平台</strong>
</p>

<p align="center">
  <a href="https://docs.archersmart.ai/latest/zh/"><img src="https://img.shields.io/badge/Docs-Archer-0969da?logo=readthedocs&amp;logoColor=white" alt="Archer 文档" /></a>
  <a href="https://github.com/archersmart/release/actions/workflows/validate.yaml"><img src="https://github.com/archersmart/release/actions/workflows/validate.yaml/badge.svg" alt="发布包校验" /></a>
  <a href="https://github.com/archersmart/release/releases"><img src="https://img.shields.io/github/v/release/archersmart/release?include_prereleases&amp;sort=date&amp;logo=github&amp;label=Release" alt="最新发布版本（含预发布版）" /></a>
  <a href="https://github.com/archersmart/release/releases"><img src="https://img.shields.io/github/downloads/archersmart/release/total?logo=github&amp;label=Downloads" alt="发布文件总下载量" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="Apache 2.0" /></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <strong>简体中文</strong>
</p>

<p align="center">
  <a href="https://github.com/archersmart/release/releases">下载</a> ·
  <a href="https://docs.archersmart.ai/latest/zh/quickstart/">快速开始</a> ·
  <a href="https://docs.archersmart.ai/latest/zh/installation/desktop/">桌面版</a> ·
  <a href="https://docs.archersmart.ai/latest/zh/installation/docker/">Docker Compose</a> ·
  <a href="https://docs.archersmart.ai/latest/zh/upgrade/docker/">服务端升级</a> ·
  <a href="https://docs.archersmart.ai/latest/zh/">用户指南</a> ·
  <a href="https://developers.archersmart.ai/zh/">开发者文档</a>
</p>

制造团队可以在 Archer 中查询业务数据、核对工程文档，让 AI 智能体按[工作区权限](https://docs.archersmart.ai/latest/zh/user-guide/access/)执行任务。本仓库提供 [桌面安装包和命令行工具](https://github.com/archersmart/release/releases)、[Docker Compose 部署文件](docker/)和[升级脚本](scripts/container/upgrade.sh)。

## 选择使用方式

| 你想做什么 | 从这里开始 |
| --- | --- |
| 在自己的电脑上试用 | [安装桌面版](https://docs.archersmart.ai/latest/zh/installation/desktop/)，选择**在本机使用**。内置服务使用 SQLite，无需单独安装数据库。 |
| 加入已有的团队 | 在浏览器打开团队服务地址，或在桌面端选择**连接其他服务器**，使用团队账号[登录服务器](https://docs.archersmart.ai/latest/zh/installation/web/)。 |
| 为团队部署服务 | 在 Linux 服务器上使用 [Docker Compose](https://docs.archersmart.ai/latest/zh/installation/docker/)，可选择内置的 PostgreSQL 16，或连接已有的 PostgreSQL 16 及以上版本。 |
| 在终端访问 Archer | 从[发布页](https://github.com/archersmart/release/releases)下载独立 CLI，查看[登录方式](https://developers.archersmart.ai/zh/reference/cli/authentication/)和[命令示例](https://developers.archersmart.ai/zh/reference/cli/operations/)。 |

## 制造业应用场景

[项目](https://docs.archersmart.ai/latest/zh/user-guide/projects-and-sessions/)把文件、会话和处理记录放在一起。管理员可以按工作区启用[行业工作台](https://docs.archersmart.ai/latest/zh/user-guide/workbenches/)，分配团队可用的数据源。

| 工作台 | 典型任务 |
| --- | --- |
| [智能销售](https://docs.archersmart.ai/latest/zh/user-guide/workbenches/sales-orders/) | 把客户发来的 Excel 订单整理成草稿，对照历史订单核对数量和交期。 |
| [设备管理](https://docs.archersmart.ai/latest/zh/user-guide/workbenches/equipment/) | 调出告警前后的测点数据，对照设备手册排查原因，维修后复查读数。 |
| [智能研发](https://docs.archersmart.ai/latest/zh/user-guide/workbenches/research/)（实验性） | 从草图开始设计，查看三维模型，在工程图上标注修改意见。 |
| APS 协同 | 对照未完工工单的交期，核对可用产能。 |
| 智能供应链 | 比较库存和用料需求，找出影响生产的缺料项。 |

## 平台架构

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./assets/architecture-zh-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="./assets/architecture-zh-light.svg" />
  <img alt="客户端、行业工作台和业务机器人通过业务本体、知识与记忆、智能体执行和 RSI 连接企业系统、文档与模型。" src="./assets/architecture-zh-light.svg" />
</picture>

明天的工单需要 100 件物料，库存只有 60 件。排产机器人可以标出 40 件的缺口，采购机器人再核对在途物料。两者使用同一套业务规则，各自只能访问获授权的数据和工具。

- **业务本体**将[数据库](https://docs.archersmart.ai/latest/zh/user-guide/data-sources/)和 [API](https://docs.archersmart.ai/latest/zh/user-guide/api/) 中的订单、工单与物料关联起来，通过[语义模型](https://docs.archersmart.ai/latest/zh/user-guide/semantic-modeling/)统一指标口径。
- **知识与记忆**保留项目经验。用 `@Wiki` 提问，点击引用即可核对[知识库](https://docs.archersmart.ai/latest/zh/user-guide/wiki/)中的手册原文。
- **智能体执行**按工作区权限调用[模型](https://docs.archersmart.ai/latest/zh/user-guide/models/)、[技能](https://docs.archersmart.ai/latest/zh/user-guide/skills/)和工具。数据查询只读。向 ERP 提交订单需要单独配置写入操作，审核通过后可查阅[外部写入记录](https://developers.archersmart.ai/zh/reference/data/operation-records/)。
- **[RSI 递归自进化](https://docs.archersmart.ai/latest/zh/user-guide/rsi-self-improvement/)** 帮助团队复盘任务结果，审核并改进规则与技能，例如调整反复延迟到货的物料预警条件。

还可以用[时序预测与回测](https://developers.archersmart.ai/zh/reference/models/time-series-forecasting/)评估需求预测效果，或用[定时任务](https://docs.archersmart.ai/latest/zh/user-guide/automation/)将交接班报告发送到飞书、企业微信、Slack 等[消息渠道](https://docs.archersmart.ai/latest/zh/user-guide/channels/)。各模块的分工见[架构指南](https://developers.archersmart.ai/zh/reference/architecture/)。

<details>
<summary><strong>支持的数据源、模型服务和消息渠道</strong></summary>

| 类型 | 可接入的服务 |
| --- | --- |
| 数据源 | MySQL、PostgreSQL、SQL Server、SQLite、ClickHouse、MongoDB、Redis，以及 REST API 和 Swagger 接口定义 |
| 模型服务 | DeepSeek、OpenAI、Gemini、Qwen 等，也支持私有部署的 OpenAI 兼容服务 |
| 消息渠道 | 飞书、企业微信、钉钉、微信、QQ、Slack、Telegram、Discord、WhatsApp。各平台支持的会话类型不同。 |

</details>

<details>
<summary><strong>产品界面预览（语义关系图谱 · 项目工作台）</strong></summary>

<p><strong>语义模型关系图谱（工业本体）</strong> — 审核 AI 建议的跨表关联，核对已生效的关系。</p>
<img src="./assets/semantic-relation-graph.png" alt="语义模型关系图谱视图" />

<p><strong>统一项目工作台与受控执行</strong> — 查看交接班记录、权限模式和工具调用。</p>
<img src="./assets/workbench-chat.png" alt="Archer 项目工作台与会话回复界面" />

</details>

## 快速开始

### 桌面版

在 [GitHub Releases](https://github.com/archersmart/release/releases) 选择版本，展开 **Assets**，按操作系统和处理器架构下载。每个版本提供的安装包可能不同，详见[环境要求](https://docs.archersmart.ai/latest/zh/installation/requirements/)和[桌面版安装指南](https://docs.archersmart.ai/latest/zh/installation/desktop/)。

| 系统 | 安装包 | 安装方法 |
| --- | --- | --- |
| macOS | `.dmg`（Apple 芯片选 `arm64`，Intel 选 `x64`） | 打开磁盘映像，将 Archer 拖到「应用程序」。 |
| Windows | `.exe` | 运行安装向导。 |
| Linux | `.AppImage` | 为下载的文件添加执行权限后启动。 |

进入工作区后，在**设置 → 模型**中选择可用的对话模型，新建项目和会话。可以先用下面的问题测试模型，无需连接企业系统。

> 客户订了 120 个支架，周一发了 80 个，周三又发了 25 个。还差多少个没发？

还需发货 **15 个**（120 − 80 − 25）。下一步可按[快速入门](https://docs.archersmart.ai/latest/zh/quickstart/)接入团队数据。

### Docker Compose 团队服务端

在 Linux（`amd64` 或 `arm64`）服务器上安装 Docker Engine 和 Docker Compose v2。建议至少准备 4 核 CPU、8 GB 内存和 200 GB 可用磁盘空间。使用本地盘或云块存储，避免 NFS。当前不支持 Rootless Docker。详见 [Docker 部署指南](https://docs.archersmart.ai/latest/zh/installation/docker/)。

> **已有部署请先看[升级与备份](#升级与备份)**。新模板默认启动 Caddy，在所有网络接口上监听 80 和 443 端口。Archer 的 17888 端口仍只绑定宿主机回环地址。

#### 第 1 步：准备部署文件

```sh
git clone https://github.com/archersmart/release.git
cd release/docker
test -f .env || cp .env.example .env
openssl rand -hex 24
```

#### 第 2 步：编辑 `.env`

- 将随机密码填入 `ARCHER_DB_PASSWORD`。已有数据库请保留原密码。
- 将 `ARCHER_TLS_HOST` 设为用户访问的域名或 IP，不加协议、端口或路径。本机试用可保留 `localhost`。如果仅允许本机访问，请同时设置 `ARCHER_TLS_HTTP_PORT=127.0.0.1:80` 和 `ARCHER_TLS_HTTPS_PORT=127.0.0.1:443`。
- 如果 80 和 443 已由其他代理使用，设置 `COMPOSE_FILE=docker-compose.yml` 关闭内置 Caddy。其他证书模式和外部数据库配置见下方表格。
- 默认镜像为 `archersmart/archer:latest`。如需指定候选版本，请设置 `ARCHER_VERSION=0.1.0-rc1`。`ARCHER_IMAGE` 会覆盖版本选择。正式部署建议[固定镜像摘要](SECURITY.md)。

#### 第 3 步：启动并检查服务

```sh
docker compose config -q
docker compose up -d
docker compose ps
curl -fsS http://127.0.0.1:17888/api/readyz
```

等待 PostgreSQL 和 Archer 都显示 `healthy` 后再检查就绪接口。若仍未就绪，可运行 `docker compose logs --tail 50 archer` 查看原因，分享日志前请去除敏感信息。

默认的 `internal` 模式由 Caddy 签发证书。首次签发后，在宿主机导出根证书，并通过可信渠道分发给需要访问 Archer 的设备。只分发 `root.crt`，不要复制 CA 私钥。

```sh
docker compose cp caddy:/data/caddy/pki/authorities/local/root.crt ./archer-ca.crt
```

#### 第 4 步：获取初始管理员密码并登录

用 `docker compose ps --no-trunc` 查看 Archer 的启动命令，选择对应的方式获取密码。

**启动命令为 `archer server` 的镜像**

```sh
docker compose exec archer docker-entrypoint.sh archer bootstrap-password
```

**启动命令为 `agentd` 的镜像**

```sh
docker compose exec archer docker-entrypoint.sh agentd bootstrap-password
```

在客户端信任内部根证书后，打开 `https://<ARCHER_TLS_HOST>`（本机默认 `https://localhost`），用 `admin` 登录并立即修改密码。关闭 Caddy 后，宿主机可直接访问 `http://127.0.0.1:17888`。团队访问请配置 [HTTPS 反向代理](https://docs.archersmart.ai/latest/zh/installation/https-and-proxy/)。

#### 其他部署方式

| 场景 | 在 `.env` 中配置 |
| --- | --- |
| 内部 HTTPS（默认） | `ARCHER_TLS_MODE=internal`。保留 `caddy-data` 卷以维持根证书信任。 |
| 公网域名 | 设置 `ARCHER_TLS_MODE=acme` 和 `ARCHER_TLS_HOST`。将域名解析到服务器并确保公网能访问 80 和 443。 |
| 已有证书 | 设置 `ARCHER_TLS_MODE=custom`。将证书链和私钥放到 `tls/server.crt` 与 `tls/server.key`，或用 `ARCHER_TLS_DIR` 指定目录。 |
| 非标准 HTTPS 端口 | 例如设置 `ARCHER_TLS_HTTPS_PORT=0.0.0.0:8443` 和 `ARCHER_TLS_REDIRECT_PORT=:8443`，访问时带上 `:8443`。 |
| 外部 PostgreSQL 16+ | 设置 `ARCHERSMART_DATABASE_URL`，使用直连或会话模式连接池。启用内置 HTTPS 时用 `COMPOSE_FILE=docker-compose.external-db.yml:docker-compose.tls.yml`，使用外部代理时去掉 `:docker-compose.tls.yml`。 |
| 宿主机项目终端 | 先启动宿主机终端执行器，再在当前 `COMPOSE_FILE` 值末尾加上 `:docker-compose.terminal.yml`。 |

Ubuntu 24.04 及以上版本如果因 AppArmor 限制导致沙箱启动失败，请让管理员按照 [Archer 的 AppArmor 配置](docker/apparmor/archer-bwrap)在宿主机安装配置文件，然后设置 `ARCHER_APPARMOR_PROFILE=archer-bwrap` 并重建 Archer 容器。

<details>
<summary><strong>自定义镜像与离线部署</strong></summary>

- **自定义镜像**。参考 [Dockerfile 模板](docker/custom/Dockerfile.example)和[构建指南](docker/custom/README.md)添加企业根证书或工具包，再将 `.env` 中的 `ARCHER_IMAGE` 设为新镜像地址。
- **离线部署**。将所需镜像和部署文件一起传到离线服务器。Archer 镜像应与 `.env` 中的标签或摘要一致。
  ```sh
  # 在有网机器拉取并导出，按服务器架构选择 linux/amd64 或 linux/arm64
  docker pull --platform linux/amd64 docker.io/archersmart/archer:latest
  docker pull --platform linux/amd64 postgres:16
  docker pull --platform linux/amd64 caddy:2-alpine
  docker save -o archer-images.tar docker.io/archersmart/archer:latest postgres:16 caddy:2-alpine

  # 复制镜像包与 release/ 到离线主机，按上文配置 docker/.env 后启动
  docker load -i archer-images.tar
  cd release/docker && docker compose up -d --pull never
  ```

</details>

### 独立命令行工具

在[发布页](https://github.com/archersmart/release/releases)选择同一版本的 CLI 压缩包和 `checksums.txt`。下面以 Linux x86-64 为例。请根据发布附件调整 `TAG` 和 `TARGET`（如 `linux-arm64`、`darwin-arm64`、`darwin-x64`）。建议在空目录中执行。

```sh
TAG=v0.1.0-rc1
VERSION=${TAG#v}
TARGET=linux-amd64
archive="archer-${VERSION}-${TARGET}.tar.gz"
base="https://github.com/archersmart/release/releases/download/${TAG}"
curl -fsSLO "$base/$archive" && curl -fsSLO "$base/checksums.txt"
```

按系统选择一条[校验命令](SECURITY.md)，确认对应文件显示 `OK` 后再解压。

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

## 升级与备份

在桌面端打开**设置 → 关于**，检查可用更新。应用会验证更新清单的签名和安装包的 SHA-256。使用内网镜像时，请参阅[桌面端升级](https://docs.archersmart.ai/latest/zh/upgrade/desktop/)和[签名校验](SECURITY.md)。

**已有 Compose 部署**请保留原 `.env`、项目名和卷名。缺少 `COMPOSE_FILE` 的默认部署仍使用原来的回环端口，不会自动启用 Caddy。切换前先运行 `docker compose config --services` 核对服务清单。

- 此前使用自有证书时，设置 `ARCHER_TLS_MODE=custom` 和实际的 `ARCHER_TLS_HOST`。旧的 `ARCHER_TLS_CERT_FILE`、`ARCHER_TLS_KEY_FILE` 请改为 `ARCHER_TLS_DIR` 下的 `server.crt`、`server.key`。保留手写的 Caddyfile 时显式指定 `ARCHER_TLS_CADDYFILE=./Caddyfile`。
- 首次启动并确认各卷已创建后，可设置 `ARCHER_DATA_VOLUME_EXTERNAL=true` 和 `ARCHER_POSTGRES_VOLUME_EXTERNAL=true` 保护默认数据卷。使用 Caddy 时也请保留并备份 `caddy-data` 和 `caddy-config`。不要运行 `docker compose down -v`。
- 升级脚本一次只使用一个 Compose 文件。使用内置 HTTPS 时，在 `.env` 中显式设置 `ARCHERSMART_PUBLIC_URL`（如 `https://archer.example.com`）和 `ARCHERSMART_TRUSTED_HTTP_HOSTS`（如 `archer.example.com`），避免单独重建服务时丢失代理设置。升级后用原有的完整配置运行 `docker compose up -d`，并检查 HTTPS 登录。

升级 Docker 服务端前，先[备份数据库、数据卷和加密密钥](https://docs.archersmart.ai/latest/zh/installation/backup-and-recovery/)，并妥善保管 `.env`。在宿主机的 `release/docker` 目录执行[升级流程](https://docs.archersmart.ai/latest/zh/upgrade/docker/)。以下示例适用于默认的内置 PostgreSQL 部署。

1. 将 `TARGET_VERSION` 设为目标版本号（不带 `v`），确认数据卷名称后运行预检。自定义卷请替换默认值，绑定挂载请改用 `--data-dir`。

   ```sh
   export ARCHER_DATA_VOLUME=archer_archer-data
   archer server upgrade --target-version "${TARGET_VERSION:?Set TARGET_VERSION}" --dry-run
   ```

2. 预检通过后，将 `IMAGE` 和 `DIGEST` 设为目标镜像和对应的 `sha256:…` 摘要。通过 `ARCHER_TOKEN` 提供平台管理员令牌，执行升级。

   ```sh
   archer server upgrade --target-version "${TARGET_VERSION:?Set TARGET_VERSION}" \
     --image "${IMAGE:?Set IMAGE}" --digest "${DIGEST:?Set DIGEST}" \
     --compose-file ./docker-compose.yml --env-file ./.env
   ```

宿主机未安装 CLI 时，可把上述命令中的 `archer server upgrade` 替换为 `bash ../scripts/container/upgrade.sh`，其余参数保持不变。脚本会等待运行中的任务结束，创建升级前快照，并在重启后检查服务健康和版本。验收失败时会尝试回滚。

## 文档、支持与安全

- [用户指南](https://docs.archersmart.ai/latest/zh/) · [开发者文档](https://developers.archersmart.ai/zh/)
- [发布说明](https://docs.archersmart.ai/latest/zh/release-notes/) · [GitHub Releases](https://github.com/archersmart/release/releases)
- [故障排查](https://docs.archersmart.ai/latest/zh/troubleshooting/) · [FAQ](https://docs.archersmart.ai/latest/zh/faq/)
- [GitHub Issues](https://github.com/archersmart/release/issues) · [支持与反馈](SUPPORT.md)
- [安全漏洞上报与完整性校验](SECURITY.md)

## 许可说明

本仓库中的部署清单、配置模板与辅助脚本采用 [Apache License 2.0](LICENSE) 开源许可。通过 GitHub Releases 与 Docker Hub 分发的 Archer 桌面安装包、CLI 二进制与容器镜像适用 Archer 产品许可协议。
