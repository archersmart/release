#!/usr/bin/env bash
# Check the published files in isolation. Do not use or overwrite a local .env.
set -euo pipefail
cd "$(dirname "$0")/../../docker"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp .env.example "$tmp/.env"
cp docker-compose*.yml Caddyfile.{internal,acme,custom} "$tmp/"
grep -q '^profile archer-bwrap ' apparmor/archer-bwrap
cd "$tmp"

# Supply a throwaway credential for interpolation only. No containers are started.
export ARCHER_DB_PASSWORD=compose-test
unset COMPOSE_FILE COMPOSE_PROJECT_NAME ARCHER_IMAGE ARCHER_VERSION ARCHER_TLS_MODE
unset ARCHER_TLS_CADDYFILE ARCHER_TLS_HOST ARCHER_TLS_REDIRECT_PORT ARCHER_APPARMOR_PROFILE
unset ARCHERSMART_PUBLIC_URL ARCHERSMART_TRUSTED_HTTP_HOSTS ARCHER_PORT
export ARCHERSMART_DATABASE_URL=postgres://archer@pg.invalid:5432/archer

check_gateway() {
  local mode="$1" origin="$2" cfg
  cfg=$(docker compose config --format json)
  jq -e --arg mode "$mode" --arg origin "$origin" '
    .services.archer as $app |
    $app.build == null and
    $app.ports[0].host_ip == "127.0.0.1" and
    $app.environment.ARCHERSMART_PUBLIC_URL == ("https://" + $origin) and
    $app.environment.ARCHERSMART_TRUSTED_HTTP_HOSTS == $origin and
    (.services.caddy.volumes | any(.target == "/etc/caddy/Caddyfile" and
      .read_only and (.source | endswith("/Caddyfile." + $mode)))) and
    (.services.caddy.volumes | any(.target == "/data" and .type == "volume"))
  ' <<<"$cfg" >/dev/null
  test -s "Caddyfile.$mode"
  echo "Verified $mode HTTPS for $origin"
}

# No explicit -f here: exercise the COMPOSE_FILE a new installation actually reads.
check_gateway internal localhost
ARCHER_TLS_MODE=acme ARCHER_TLS_HOST=archer.example.com check_gateway acme archer.example.com
ARCHER_TLS_MODE=custom ARCHER_TLS_HOST=plant.example.com ARCHER_TLS_REDIRECT_PORT=:8443 \
  ARCHER_TLS_HTTPS_PORT=127.0.0.1:8443 check_gateway custom plant.example.com:8443
COMPOSE_FILE=docker-compose.external-db.yml:docker-compose.tls.yml check_gateway internal localhost

# An existing .env without COMPOSE_FILE must retain the original loopback deployment.
sed '/^COMPOSE_FILE=/d' .env > legacy.env
docker compose --env-file legacy.env config --format json | jq -e '
  (.services | keys == ["archer","postgres"]) and
  .services.archer.ports[0].host_ip == "127.0.0.1" and
  .volumes["archer-data"].name == "archer_archer-data" and
  .volumes["postgres-data"].name == "archer_postgres-data"
' >/dev/null
ARCHER_APPARMOR_PROFILE=archer-bwrap docker compose config --format json |
  jq -e '.services.archer.security_opt | index("apparmor=archer-bwrap") != null' >/dev/null

for base in docker-compose.yml docker-compose.external-db.yml; do
  docker compose -f "$base" config -q
  docker compose -f "$base" -f docker-compose.tls.yml config -q
  docker compose -f "$base" -f docker-compose.tls.yml -f docker-compose.terminal.yml config -q
done
