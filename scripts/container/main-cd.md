# Docker Compose 主线自动升级

[English](../../docker/systemd/README.md)

默认关闭。启用定时器后，宿主机每 5 分钟检查一次签名镜像 `archersmart/archer:main`。初始模式只验签和预拉，启用自动切换后才会在空闲时备份并升级。保留现有 WireGuard 入口。

## 安装前确认

- Linux AMD64 或 ARM64，已安装 Docker Engine、Compose v2 或更新版本、systemd、Bash、tar、curl、sha256sum 和 CA 证书。无需安装 Python 或 Go。升级工具在宿主机运行，应用容器不挂载 Docker 套接字。
- 使用[自带 PostgreSQL 的单实例部署](../../docker/docker-compose.yml)，数据库和数据卷由这套 Archer 独用。留出两份镜像、数据库备份和整个运行态卷的空间。外接库、SQLite 或共享存储请保持观察模式。
- 从可信渠道取得镜像验签公钥（Ed25519 PEM）和平台管理员 API Key。可选配置 Slack Webhook。
- 当前服务的管理员接口 `GET /api/server/drain` 必须返回 `X-Archer-Drain-Ownership: 1`。旧版先在维护窗口手动升级一次。

## 安装与配置

选择[正式发布页](https://github.com/archersmart/release/releases)上包含升级工具的版本。设置带 `v` 的版本号 `VERSION`，从可信来源取得本机架构对应的 `SHA256`，例如经过签名验证的 `checksums.txt`。下载校验值和运行时的镜像验签公钥用途不同。

在仓库根目录以管理员身份运行。安装器会选择 `archer-upgrader-linux-amd64` 或 `archer-upgrader-linux-arm64`。离线安装时将版本号换成本机二进制路径。

```sh
docker/systemd/install.sh "$VERSION" "$SHA256"
/usr/local/bin/archer-upgrader --help
```

安装器保留已有配置，不会启动定时器。如果已安装旧版，先停定时器，用旧工具处理完未完成的升级，再安装并检查 systemd 覆盖配置。

按[示例](../../docker/systemd/config.example.json)修改 `/etc/archer-cd/config.json`。填写部署目录和实际启动文件列表。显式传入的文件列表会覆盖 `COMPOSE_FILE`。使用 Caddy 时保留 `docker-compose.tls.yml`。API 使用宿主机回环 HTTP 地址。公钥、管理员密钥和 Slack 地址分别写入仅服务账号可读的文件。不要写入仓库或应用的 `.env`。省略 `slack` 时，失败消息只保存在本机队列中。

## 先观察，再启用

```sh
archer-upgrader check
archer-upgrader status
systemctl enable --now archer-main-cd.timer
systemctl list-timers archer-main-cd.timer
```

1. 将实际运行的旧镜像固定到原部署的 `.env` 中，保留唯一一行 `ARCHER_IMAGE=docker.io/archersmart/archer@sha256:<当前摘要>`。
2. 用 `/api/version` 的完整提交号填写 `initialCommit`，将 `check` 报告的目标序号核实后填入 `firstSequence`。确认存储独用并在隔离副本演练恢复后，设置 `dedicatedDatabase=true`。
3. 停止定时器，在有人值守时运行 `archer-upgrader upgrade`。快照耗时计入停机时间。核对登录、文件和任务。
4. 用 `systemctl edit archer-main-cd.service` 写入以下覆盖配置，再启动定时器。

```ini
[Service]
ExecStart=
ExecStart=/usr/local/bin/archer-upgrader upgrade --config /etc/archer-cd/config.json
```

## 暂停与恢复

执行 `systemctl disable --now archer-main-cd.timer` 停止新检查，等待当前事务结束。不要同时手动替换容器。

失败的试运行会尝试**用快照替换专用数据库和整个运行态卷**，并隔离坏镜像。中断后先用 `archer-upgrader status` 查看状态，再用 `upgrade` 恢复未完成的操作。`archer-upgrader rollback` 仅用于尚未提交的试运行。已经允许写入时禁止自动回灌旧数据。恢复暂停时，保留状态文件、快照、旧镜像和现场数据，核查后再继续。
