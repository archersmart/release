#!/usr/bin/env bash
# Install a verified release binary. Never start the service or enable switching.
set -euo pipefail
if [[ $# -ne 2 || ! $2 =~ ^[a-f0-9]{64}$ ]]; then
  echo "Usage: $0 <vX.Y.Z|local-binary> <trusted-sha256>" >&2
  exit 2
fi

[[ $(uname -s) == Linux ]] || { echo 'Linux host required' >&2; exit 1; }
case $(uname -m) in
  x86_64) arch=amd64 ;;
  aarch64|arm64) arch=arm64 ;;
  *) echo 'Expected x86_64 or aarch64' >&2; exit 1 ;;
esac

here=$(cd -- "$(dirname -- "$0")" && pwd)
root=${DESTDIR:-}
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
if [[ $1 =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  curl --proto '=https' --proto-redir '=https' -fsSL --max-time 180 \
    "https://github.com/archersmart/release/releases/download/$1/archer-upgrader-linux-$arch" \
    -o "$tmp/upgrader"
else
  cp -- "$1" "$tmp/upgrader"
fi
(cd "$tmp" && printf '%s  upgrader\n' "$2" | sha256sum -c -)
install -d -m 0755 "$root/usr/local/bin" "$root/etc/systemd/system"
install -d -m 0700 "$root/etc/archer-cd" "$root/var/lib/archer-cd"
install -m 0755 "$tmp/upgrader" "$root/usr/local/bin/archer-upgrader.new"
mv -f "$root/usr/local/bin/archer-upgrader.new" "$root/usr/local/bin/archer-upgrader"
install -m 0644 "$here"/archer-main-cd.{service,timer} "$root/etc/systemd/system/"
if [[ ! -e "$root/etc/archer-cd/config.json" ]]; then
  install -m 0600 "$here/config.example.json" "$root/etc/archer-cd/config.json"
fi
if [[ -z $root ]]; then
  systemctl daemon-reload
fi
