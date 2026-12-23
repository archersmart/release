# Security Policy / 安全策略

## Reporting a Vulnerability / 漏洞上报

Please **do not** disclose security vulnerabilities in public GitHub issues.

请**不要**在公开 Issue 中披露安全漏洞，请优先通过以下私有渠道上报：

- **GitHub Private Vulnerability Reporting**（推荐）：前往 [Security Advisories](https://github.com/archersmart/release/security/advisories/new) 提交加密漏洞报告。

上报时请尽量提供：受影响的版本号、部署形态（Desktop / Docker Compose）、复现步骤及潜在影响范围。

---

## Verifying Official Release Integrity / 校验官方发布完整性

### 1. Signed Release Manifests (Ed25519)

Official update feeds at `https://updates.archersmart.ai` sign raw UTF-8 manifest bytes (`stable-manifest.json` and `nightly-manifest.json`) with Ed25519 (`*.sig` contains the base64-encoded 64-byte signature).

**Pinned Production Ed25519 Public Key (SPKI PEM)**:

```pem
-----BEGIN PUBLIC KEY-----
MCowBQYDK2VwAyEAJQ04LusttbpQmhmeD86/PT93auM1TmaOh2bgOUgN/Rw=
-----END PUBLIC KEY-----
```

Verify a live manifest locally with Node.js (20+):

```sh
curl -fsSL https://updates.archersmart.ai/nightly-manifest.json -o manifest.json
curl -fsSL https://updates.archersmart.ai/nightly-manifest.json.sig -o manifest.json.sig

node -e '
  const fs = require("node:fs");
  const crypto = require("node:crypto");
  const pub = [
    "-----BEGIN PUBLIC KEY-----",
    "MCowBQYDK2VwAyEAJQ04LusttbpQmhmeD86/PT93auM1TmaOh2bgOUgN/Rw=",
    "-----END PUBLIC KEY-----",
  ].join("\n");
  const ok = crypto.verify(
    null,
    fs.readFileSync("manifest.json"),
    crypto.createPublicKey(pub),
    Buffer.from(fs.readFileSync("manifest.json.sig", "utf8").trim(), "base64"),
  );
  console.log("Ed25519 signature valid:", ok);
  process.exit(ok ? 0 : 1);
'
```

### 2. Standalone CLI & Desktop Installer Checksums (SHA-256)

- **Standalone `archer` CLI archives**: download `checksums.txt` alongside the `.tar.gz` archive from [GitHub Releases](https://github.com/archersmart/release/releases) and verify:

```sh
# macOS
shasum -a 256 -c checksums.txt --ignore-missing

# Linux
sha256sum -c checksums.txt --ignore-missing
```

- **Desktop installers (`.dmg` / `.zip` / `.exe` / `.AppImage`)**: compare local `shasum -a 256` against the `latest.artifacts.<platform>.sha256` field in the verified signed manifest.

### 3. Docker Container Images (SHA-256 Digest)

For production deployments and host upgrades (`archer server upgrade` / `scripts/container/upgrade.sh`), always pin the immutable `sha256:...` digest published in the Release notes or signed manifest (`latest.serverImages.<arch>.digest`).
