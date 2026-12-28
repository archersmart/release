#!/usr/bin/env bash
# Exercise both architectures without downloading or activating a release.
set -euo pipefail
cd "$(dirname "$0")"
testdir=$(mktemp -d)
trap 'rm -rf -- "$testdir"' EXIT
export DESTDIR="$testdir/root"
mkdir -p "$testdir/bin"
export PATH="$testdir/bin:$PATH"
cat >"$testdir/bin/uname" <<'SH'
#!/usr/bin/env bash
if [[ $1 == -s ]]; then echo Linux; else echo "$MACHINE"; fi
SH
cat >"$testdir/bin/curl" <<'SH'
#!/usr/bin/env bash
set -eu
[[ "$*" == *"https://github.com/archersmart/release/releases/download/v1.2.3/archer-upgrader-linux-$ARCH -o "* ]]
cp "$FIXTURE" "${!#}"
SH
chmod +x "$testdir/bin/"*
export FIXTURE="$testdir/fixture"
cp /bin/true "$FIXTURE"
sum=$(sha256sum "$FIXTURE" | cut -d ' ' -f 1)
if MACHINE=x86_64 ./install.sh "$FIXTURE" "$(printf '%064d' 0)"; then exit 1; fi
test ! -e "$DESTDIR/usr/local/bin/archer-upgrader"
MACHINE=x86_64 ARCH=amd64 ./install.sh v1.2.3 "$sum"
cmp config.example.json "$DESTDIR/etc/archer-cd/config.json"
echo preserved >"$DESTDIR/etc/archer-cd/config.json"
MACHINE=aarch64 ARCH=arm64 ./install.sh v1.2.3 "$sum"
MACHINE=aarch64 ./install.sh "$FIXTURE" "$sum"
grep -qx preserved "$DESTDIR/etc/archer-cd/config.json"
test -x "$DESTDIR/usr/local/bin/archer-upgrader"
cd "$DESTDIR/etc/systemd/system"
grep -qx 'ExecStart=/usr/local/bin/archer-upgrader check --config /etc/archer-cd/config.json' archer-main-cd.service
grep -qx 'OnCalendar=\*:0/5' archer-main-cd.timer
sed -i "s|ExecStart=/usr/local|ExecStart=$DESTDIR/usr/local|" archer-main-cd.service
systemd-analyze verify archer-main-cd.{service,timer}
