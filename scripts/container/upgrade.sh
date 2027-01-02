#!/usr/bin/env bash
# 7-step atomic Docker Compose server upgrade script with automatic rollback.
set -euo pipefail

DOCKER_BIN="${DOCKER_BIN:-docker}"
CURL_BIN="${CURL_BIN:-curl}"
PG_DUMP_BIN="${PG_DUMP_BIN:-pg_dump}"
PG_RESTORE_BIN="${PG_RESTORE_BIN:-pg_restore}"
DF_BIN="${DF_BIN:-df}"
POLL_INTERVAL="${UPGRADE_POLL_INTERVAL:-2}"

TARGET_VERSION=""
TARGET_IMAGE=""
TARGET_DIGEST=""
MIN_UPGRADABLE_VERSION=""
UPGRADE_NAME=""
API_URL="${ARCHER_API_URL:-http://127.0.0.1:17888}"
API_TOKEN="${ARCHER_TOKEN:-}"
COMPOSE_FILE="./docker-compose.yml"
ENV_FILE="./.env"
DATA_DIR=""
DATA_VOLUME="${ARCHER_DATA_VOLUME:-archer-data}"
BACKUP_ROOT="./backups"
DRAIN_TIMEOUT=120
HEALTH_TIMEOUT=90
MIN_FREE_KB=524288
FORCE_DRAIN=false
DRY_RUN=false

usage() {
  cat >&2 <<'EOF'
Usage: upgrade.sh --target-version <semver> [options]

Options:
  --target-version <ver>          Target SemVer version (required)
  --image <ref>                   Target container image reference
  --digest <sha256:...>           Expected pinned image digest
  --min-upgradable-version <ver>  Minimum upgradable current SemVer version
  --upgrade-name <name>           ServerUpgrade CRD resource name for status updates
  --api-url <url>                 Archer API base URL (default: http://127.0.0.1:17888)
  --token <token>                 Platform Admin Bearer token (or env ARCHER_TOKEN)
  --compose-file <path>           Path to docker-compose.yml (default: ./docker-compose.yml)
  --env-file <path>               Path to .env file (default: ./.env)
  --data-dir <path>               Host path to Archer data directory (optional; defaults to Docker volume)
  --backup-root <path>            Backup root directory (default: ./backups)
  --drain-timeout <seconds>       Active-run drain timeout in seconds (default: 120)
  --health-timeout <seconds>      Post-recreate health/version gate timeout (default: 90)
  --min-free-kb <kb>              Minimum free disk space in KiB (default: 524288)
  --force                         Proceed past drain timeout when active runs remain
  --dry-run                       Run preflight checks only without mutating state
  -h, --help                      Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --target-version) TARGET_VERSION="${2:-}"; shift 2 ;;
    --image) TARGET_IMAGE="${2:-}"; shift 2 ;;
    --digest) TARGET_DIGEST="${2:-}"; shift 2 ;;
    --min-upgradable-version) MIN_UPGRADABLE_VERSION="${2:-}"; shift 2 ;;
    --upgrade-name) UPGRADE_NAME="${2:-}"; shift 2 ;;
    --api-url) API_URL="${2:-}"; shift 2 ;;
    --token) API_TOKEN="${2:-}"; shift 2 ;;
    --compose-file) COMPOSE_FILE="${2:-}"; shift 2 ;;
    --env-file) ENV_FILE="${2:-}"; shift 2 ;;
    --data-dir) DATA_DIR="${2:-}"; shift 2 ;;
    --backup-root) BACKUP_ROOT="${2:-}"; shift 2 ;;
    --drain-timeout) DRAIN_TIMEOUT="${2:-}"; shift 2 ;;
    --health-timeout) HEALTH_TIMEOUT="${2:-}"; shift 2 ;;
    --min-free-kb) MIN_FREE_KB="${2:-}"; shift 2 ;;
    --force) FORCE_DRAIN=true; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage; exit 2 ;;
  esac
done

API_URL="${API_URL%/}"

utc_now() {
  date -u +"%Y-%m-%dT%H:%M:%SZ"
}

log_info() {
  printf '[upgrade %s] %s\n' "$(utc_now)" "$*"
}

log_err() {
  printf '[upgrade %s] ERROR: %s\n' "$(utc_now)" "$*" >&2
}

json_escape() {
  printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/	/\\t/g'
}

is_valid_semver() {
  printf '%s' "$1" | grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$'
}

# Compare two SemVer 2.0.0 strings: prints -1 (a<b), 0 (a==b), or 1 (a>b).
semver_compare() {
  local a="$1" b="$2"
  local a_core="${a%%+*}" b_core="${b%%+*}"
  local a_pre="" b_pre=""
  case "$a_core" in *-*) a_pre="${a_core#*-}"; a_core="${a_core%%-*}" ;; esac
  case "$b_core" in *-*) b_pre="${b_core#*-}"; b_core="${b_core%%-*}" ;; esac

  local a1 a2 a3 b1 b2 b3
  IFS=. read -r a1 a2 a3 <<< "$a_core"
  IFS=. read -r b1 b2 b3 <<< "$b_core"
  for pair in "$a1:$b1" "$a2:$b2" "$a3:$b3"; do
    local x="${pair%%:*}" y="${pair##*:}"
    if [ "$x" -lt "$y" ]; then echo -1; return 0; fi
    if [ "$x" -gt "$y" ]; then echo 1; return 0; fi
  done

  if [ -z "$a_pre" ] && [ -z "$b_pre" ]; then echo 0; return 0; fi
  if [ -z "$a_pre" ]; then echo 1; return 0; fi
  if [ -z "$b_pre" ]; then echo -1; return 0; fi
  if [ "$a_pre" = "$b_pre" ]; then echo 0; return 0; fi

  # SemVer 2.0.0 prerelease precedence: compare dot-separated identifiers left to right.
  local -a a_ids=() b_ids=()
  IFS=. read -r -a a_ids <<< "$a_pre"
  IFS=. read -r -a b_ids <<< "$b_pre"
  local a_len="${#a_ids[@]}" b_len="${#b_ids[@]}"
  local min_len="$a_len"
  if [ "$b_len" -lt "$min_len" ]; then min_len="$b_len"; fi

  local i=0
  while [ "$i" -lt "$min_len" ]; do
    local ai="${a_ids[$i]}" bi="${b_ids[$i]}"
    if [ "$ai" != "$bi" ]; then
      local a_num=false b_num=false
      [[ "$ai" =~ ^[0-9]+$ ]] && a_num=true
      [[ "$bi" =~ ^[0-9]+$ ]] && b_num=true
      if [ "$a_num" = true ] && [ "$b_num" = true ]; then
        if [ "$((10#$ai))" -lt "$((10#$bi))" ]; then echo -1; else echo 1; fi
        return 0
      fi
      # Numeric identifiers always have lower precedence than non-numeric identifiers.
      if [ "$a_num" = true ]; then echo -1; return 0; fi
      if [ "$b_num" = true ]; then echo 1; return 0; fi
      if [ "$ai" \< "$bi" ]; then echo -1; else echo 1; fi
      return 0
    fi
    i=$((i + 1))
  done

  if [ "$a_len" -lt "$b_len" ]; then echo -1; return 0; fi
  if [ "$a_len" -gt "$b_len" ]; then echo 1; return 0; fi
  echo 0
}

read_env_key() {
  local key="$1"
  if [ ! -f "$ENV_FILE" ]; then
    return 0
  fi
  local line
  line=$(grep -E "^${key}=" "$ENV_FILE" | tail -n 1 || true)
  if [ -n "$line" ]; then
    local val="${line#*=}"
    val="${val%\"}"
    val="${val#\"}"
    val="${val%\'}"
    val="${val#\'}"
    printf '%s' "$val"
  fi
}

update_env_atomic() {
  local new_ver="$1"
  local new_img="$2"
  local env_dir tmp_file
  env_dir="$(dirname "$ENV_FILE")"
  mkdir -p "$env_dir"
  tmp_file="${ENV_FILE}.tmp.$$"

  local seen_ver=false seen_img=false
  : > "$tmp_file"
  if [ -f "$ENV_FILE" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in
        ARCHER_VERSION=*)
          printf 'ARCHER_VERSION=%s\n' "$new_ver" >> "$tmp_file"
          seen_ver=true
          ;;
        ARCHER_IMAGE=*)
          printf 'ARCHER_IMAGE=%s\n' "$new_img" >> "$tmp_file"
          seen_img=true
          ;;
        *)
          printf '%s\n' "$line" >> "$tmp_file"
          ;;
      esac
    done < "$ENV_FILE"
  fi
  if [ "$seen_ver" = false ]; then
    printf 'ARCHER_VERSION=%s\n' "$new_ver" >> "$tmp_file"
  fi
  if [ "$seen_img" = false ] && [ -n "$new_img" ]; then
    printf 'ARCHER_IMAGE=%s\n' "$new_img" >> "$tmp_file"
  fi
  mv "$tmp_file" "$ENV_FILE"
}

restore_env_atomic() {
  local src_env="$1"
  local tmp_file="${ENV_FILE}.restore.$$"
  cp "$src_env" "$tmp_file"
  mv "$tmp_file" "$ENV_FILE"
}

api_request() {
  local method="$1" path="$2" body="${3:-}"
  local args=(-fsS --noproxy '*' --max-time 10 -X "$method")
  if [ "$path" = "/api/server/drain" ]; then
    args+=(-H "X-Archer-Drain-Id: $DRAIN_OWNER")
  fi
  if [ -n "$API_TOKEN" ]; then
    args+=(-H "Authorization: Bearer ${API_TOKEN}")
  fi
  if [ -n "$body" ]; then
    args+=(-H "Content-Type: application/json" -d "$body")
  fi
  "$CURL_BIN" "${args[@]}" "${API_URL}${path}"
}

json_string_field() {
  local json="$1" key="$2"
  printf '%s' "$json" | sed -nE "s/.*\"${key}\"[[:space:]]*:[[:space:]]*\"([^\"]*)\".*/\1/p" | head -n 1
}

drain_count() {
  # Only accept the flat ServerDrainResponse emitted by agentd. Unknown
  # fields or malformed counts must never be interpreted as an idle server.
  local response pattern
  response=$(cat)
  pattern='^[[:space:]]*[{][[:space:]]*"draining"[[:space:]]*:[[:space:]]*true[[:space:]]*,[[:space:]]*"activeRuns"[[:space:]]*:[[:space:]]*(0|[1-9][0-9]{0,8})[[:space:]]*(,[[:space:]]*"drainingSince"[[:space:]]*:[[:space:]]*"[0-9TZ:.-]+")?[[:space:]]*[}][[:space:]]*$'
  [[ "$response" =~ $pattern ]] || return 1
  printf '%s\n' "${BASH_REMATCH[1]}"
}

CONDITIONS_JSON=""
add_condition() {
  local ctype="$1" cstatus="$2" creason="$3" cmsg="$4"
  local entry
  entry=$(printf '{"type":"%s","status":"%s","reason":"%s","message":"%s","lastTransitionTime":"%s"}' \
    "$(json_escape "$ctype")" \
    "$(json_escape "$cstatus")" \
    "$(json_escape "$creason")" \
    "$(json_escape "$cmsg")" \
    "$(utc_now)")
  if [ -z "$CONDITIONS_JSON" ]; then
    CONDITIONS_JSON="$entry"
  else
    CONDITIONS_JSON="${CONDITIONS_JSON},${entry}"
  fi
}

patch_upgrade_status() {
  local state="$1" applied_version="${2:-}" backup_path="${3:-}"
  if [ -z "$UPGRADE_NAME" ]; then
    return 0
  fi
  local complete_field=""
  case "$state" in
    Complete|RolledBack|Failed)
      complete_field=$(printf ',"completeTime":"%s"' "$(utc_now)")
      ;;
  esac
  local payload
  payload=$(printf '{"state":"%s","previousImage":"%s","appliedVersion":"%s","backupPath":"%s"%s,"conditions":[%s]}' \
    "$(json_escape "$state")" \
    "$(json_escape "$PREVIOUS_IMAGE")" \
    "$(json_escape "$applied_version")" \
    "$(json_escape "$backup_path")" \
    "$complete_field" \
    "$CONDITIONS_JSON")
  api_request PATCH "/api/server/upgrades/${UPGRADE_NAME}/status" "$payload" >/dev/null 2>&1 || true
}

compose_cmd() {
  "$DOCKER_BIN" compose -f "$COMPOSE_FILE" --env-file "$ENV_FILE" "$@"
}

# ---------------------------------------------------------------------------
# Step 1: Preflight
# ---------------------------------------------------------------------------
if [ -z "$TARGET_VERSION" ]; then
  log_err "--target-version is required"
  usage
  exit 2
fi
if ! is_valid_semver "$TARGET_VERSION"; then
  log_err "Invalid --target-version SemVer: $TARGET_VERSION"
  exit 1
fi
if [ -n "$MIN_UPGRADABLE_VERSION" ] && ! is_valid_semver "$MIN_UPGRADABLE_VERSION"; then
  log_err "Invalid --min-upgradable-version SemVer: $MIN_UPGRADABLE_VERSION"
  exit 1
fi
if [ ! -f "$COMPOSE_FILE" ]; then
  log_err "Compose file not found: $COMPOSE_FILE"
  exit 1
fi

# Serialize with the main deployment timer on Linux, including env replacement.
if [ "$DRY_RUN" = false ] && command -v flock >/dev/null; then
  exec 9>>"${ENV_FILE}.upgrade.lock"
  flock -n 9 || { log_err "Another upgrade is in progress"; exit 1; }
fi

if [ -z "$TARGET_IMAGE" ]; then
  TARGET_IMAGE="docker.io/archersmart/archer:${TARGET_VERSION}"
fi

PREVIOUS_VERSION="$(read_env_key ARCHER_VERSION)"
PREVIOUS_IMAGE="$(read_env_key ARCHER_IMAGE)"
if version_resp=$(api_request GET "/api/version" 2>/dev/null); then
  live_ver=$(json_string_field "$version_resp" "version")
  if [ -n "$live_ver" ]; then
    PREVIOUS_VERSION="$live_ver"
  fi
fi

if [ -n "$PREVIOUS_VERSION" ] && is_valid_semver "$PREVIOUS_VERSION"; then
  if [ "$(semver_compare "$TARGET_VERSION" "$PREVIOUS_VERSION")" -le 0 ]; then
    log_err "Refusing downgrade or same-version upgrade: target=${TARGET_VERSION} <= current=${PREVIOUS_VERSION}"
    exit 1
  fi
  if [ -n "$MIN_UPGRADABLE_VERSION" ] && [ "$(semver_compare "$PREVIOUS_VERSION" "$MIN_UPGRADABLE_VERSION")" -lt 0 ]; then
    log_err "Current version ${PREVIOUS_VERSION} is below minUpgradableVersion ${MIN_UPGRADABLE_VERSION}"
    exit 1
  fi
fi

DATABASE_URL="${ARCHERSMART_DATABASE_URL:-$(read_env_key ARCHERSMART_DATABASE_URL)}"
DB_BACKEND="sqlite"
BUNDLED_POSTGRES=false
PG_SERVICE="postgres"
PG_USER="${ARCHER_DB_USER:-$(read_env_key ARCHER_DB_USER)}"
PG_PASSWORD="${ARCHER_DB_PASSWORD:-$(read_env_key ARCHER_DB_PASSWORD)}"
PG_DATABASE="${ARCHER_DB_NAME:-$(read_env_key ARCHER_DB_NAME)}"
PG_USER="${PG_USER:-archer}"
PG_DATABASE="${PG_DATABASE:-archer}"
if [[ "$DATABASE_URL" == postgres://* || "$DATABASE_URL" == postgresql://* ]]; then
  DB_BACKEND="postgres"
elif [ "$DRY_RUN" = true ]; then
  # Keep dry-run side-effect free. A simple Compose source check is enough for
  # the informational backend label and avoids invoking Docker during preflight.
  if grep -Eq '^[[:space:]]+postgres:' "$COMPOSE_FILE"; then
    DB_BACKEND="postgres"
    BUNDLED_POSTGRES=true
  fi
else
  COMPOSE_SERVICES=$(compose_cmd config --services 2>/dev/null) || {
    log_err "Unable to resolve Compose services while detecting the database backend"
    exit 1
  }
  if printf '%s\n' "$COMPOSE_SERVICES" | grep -Fxq "$PG_SERVICE"; then
    DB_BACKEND="postgres"
    BUNDLED_POSTGRES=true
  fi
fi

ENV_DEK="${ARCHERSMART_STORAGE_DEK:-$(read_env_key ARCHERSMART_STORAGE_DEK)}"
if [ -z "$ENV_DEK" ]; then
  if [ -n "$DATA_DIR" ]; then
    if [ ! -s "${DATA_DIR}/storage_dek" ]; then
      log_err "Missing storage_dek: set ARCHERSMART_STORAGE_DEK or ensure ${DATA_DIR}/storage_dek exists"
      exit 1
    fi
  else
    if ! "$DOCKER_BIN" run --rm -v "${DATA_VOLUME}:/src:ro" alpine:3.20 test -s /src/storage_dek; then
      log_err "Missing storage_dek: set ARCHERSMART_STORAGE_DEK or ensure ${DATA_VOLUME}:/storage_dek exists"
      exit 1
    fi
  fi
fi

mkdir -p "$BACKUP_ROOT"
FREE_KB=$("$DF_BIN" -Pk "$BACKUP_ROOT" | awk 'NR==2 {print $4}')
REQUIRED_KB="$MIN_FREE_KB"
if [ "$DB_BACKEND" = "sqlite" ] && [ -n "$DATA_DIR" ]; then
  SQLITE_DB_FILE=""
  if [ -f "${DATA_DIR}/archer/archer.db" ]; then
    SQLITE_DB_FILE="${DATA_DIR}/archer/archer.db"
  elif [ -f "${DATA_DIR}/archer.db" ]; then
    SQLITE_DB_FILE="${DATA_DIR}/archer.db"
  fi
  if [ -n "$SQLITE_DB_FILE" ]; then
    DB_BYTES=$(wc -c < "$SQLITE_DB_FILE" | tr -d ' ')
    DOUBLE_DB_KB=$(( (DB_BYTES * 2) / 1024 + 1 ))
    if [ "$DOUBLE_DB_KB" -gt "$REQUIRED_KB" ]; then
      REQUIRED_KB="$DOUBLE_DB_KB"
    fi
  fi
fi
if [ -z "$FREE_KB" ] || [ "$FREE_KB" -lt "$REQUIRED_KB" ]; then
  log_err "Insufficient free disk space in ${BACKUP_ROOT}: available=${FREE_KB:-0}KiB required=${REQUIRED_KB}KiB"
  exit 1
fi

UPGRADE_ID="${UPGRADE_NAME:-${ARCHER_UPGRADE_ID:-$(date -u +"%Y%m%dT%H%M%SZ")}}"
BACKUP_DIR="${BACKUP_ROOT}/pre-${TARGET_VERSION}-${UPGRADE_ID}"

log_info "Step 1/7 Preflight passed (current=${PREVIOUS_VERSION:-unknown} -> target=${TARGET_VERSION}, db=${DB_BACKEND}, backup=${BACKUP_DIR})"

if [ "$DRY_RUN" = true ]; then
  log_info "Dry run complete; no changes made."
  exit 0
fi

add_condition "PreflightPassed" "True" "Ready" "Version, DEK, and disk space checks passed"
patch_upgrade_status "Running" "" "$BACKUP_DIR"

# ---------------------------------------------------------------------------
# Step 2: Online Pull + Digest Verification (before stopping archer)
# ---------------------------------------------------------------------------
PULL_REF="$TARGET_IMAGE"
if [ -n "$TARGET_DIGEST" ] && [[ "$TARGET_IMAGE" != *@sha256:* ]]; then
  PULL_REF="${TARGET_IMAGE}@${TARGET_DIGEST}"
fi
log_info "Step 2/7 Pulling target image online: ${PULL_REF}"
if ! "$DOCKER_BIN" pull "$PULL_REF"; then
  add_condition "ImagePulled" "False" "PullFailed" "Failed to pull ${PULL_REF}"
  patch_upgrade_status "Failed" "" "$BACKUP_DIR"
  log_err "Image pull failed before stopping archer"
  exit 1
fi

if [ -n "$TARGET_DIGEST" ]; then
  INSPECTED=$("$DOCKER_BIN" image inspect "$PULL_REF" --format '{{range .RepoDigests}}{{.}}{{"\n"}}{{end}}{{.Id}}' 2>/dev/null || true)
  if ! printf '%s\n' "$INSPECTED" | grep -Fq "$TARGET_DIGEST"; then
    add_condition "ImagePulled" "False" "DigestMismatch" "Pulled image digest did not match expected ${TARGET_DIGEST}"
    patch_upgrade_status "Failed" "" "$BACKUP_DIR"
    log_err "Image digest mismatch: expected ${TARGET_DIGEST}, got: ${INSPECTED}"
    exit 1
  fi
fi
add_condition "ImagePulled" "True" "DigestVerified" "Pulled and verified ${PULL_REF} before stop"
patch_upgrade_status "Running" "" "$BACKUP_DIR"

# ---------------------------------------------------------------------------
# Step 3: Graceful Drain & Clean Stop
# ---------------------------------------------------------------------------
log_info "Step 3/7 Draining active Agent runs (timeout=${DRAIN_TIMEOUT}s, force=${FORCE_DRAIN})"
DRAIN_OWNER=$(od -An -N16 -tx1 /dev/urandom | tr -d '[:space:]')
[[ "$DRAIN_OWNER" =~ ^[0-9a-f]{32}$ ]] || exit 1
drain_deadline=$(( $(date +%s) + DRAIN_TIMEOUT ))
active_runs=0
drained_cleanly=false
while true; do
  if drain_resp=$(api_request POST "/api/server/drain" 2>/dev/null) &&
      active_runs=$(printf '%s' "$drain_resp" | drain_count); then
    if [ "$active_runs" -eq 0 ]; then
      drained_cleanly=true
      break
    fi
    log_info "Waiting for ${active_runs} active Agent run(s) to finish..."
  else
    # Only an owner-aware server can safely release an ambiguous request.
    if "$CURL_BIN" -fsS --noproxy '*' --max-time 10 -D - -o /dev/null \
        -H "Authorization: Bearer ${API_TOKEN}" "${API_URL}/api/server/drain" 2>/dev/null | grep -i '^X-Archer-Drain-Ownership: 1' >/dev/null; then
      api_request DELETE "/api/server/drain" >/dev/null 2>&1 || true
    fi
    add_condition "Drained" "False" "DrainUnknown" "Could not verify active Agent runs"
    patch_upgrade_status "Failed" "" "$BACKUP_DIR"
    log_err "Cannot confirm drain state; refusing to stop archer"
    exit 1
  fi
  if [ "$(date +%s)" -ge "$drain_deadline" ]; then
    break
  fi
  sleep "$POLL_INTERVAL"
done

if [ "$drained_cleanly" = false ] && [ "$FORCE_DRAIN" != true ]; then
  api_request DELETE "/api/server/drain" >/dev/null 2>&1 || true
  add_condition "Drained" "False" "DrainTimeout" "Timed out with ${active_runs} active runs remaining"
  patch_upgrade_status "Failed" "" "$BACKUP_DIR"
  log_err "Drain timed out with ${active_runs} active runs remaining; pass --force to override"
  exit 1
fi

if [ "$drained_cleanly" = true ]; then
  add_condition "Drained" "True" "Idle" "Zero active agent runs remaining"
else
  add_condition "Drained" "True" "Forced" "Proceeded past drain timeout with --force (${active_runs} active runs)"
fi

log_info "Stopping archer container cleanly..."
compose_cmd stop archer

# ---------------------------------------------------------------------------
# Step 4: Immutable Pre-Upgrade Snapshot
# ---------------------------------------------------------------------------
log_info "Step 4/7 Creating immutable pre-upgrade snapshot in ${BACKUP_DIR}"
if [ -d "$BACKUP_DIR" ]; then
  if [ -f "${BACKUP_DIR}/snapshot.meta" ]; then
    log_info "Preserving existing immutable pre-upgrade snapshot at ${BACKUP_DIR} (retry-safe)"
  else
    log_err "Backup directory ${BACKUP_DIR} already exists without snapshot.meta; refusing to overwrite"
    compose_cmd up -d archer || true
    exit 1
  fi
else
  mkdir -p "$BACKUP_DIR"
  if [ -f "$ENV_FILE" ]; then
    cp "$ENV_FILE" "${BACKUP_DIR}/.env.bak"
  fi
  if [ "$DB_BACKEND" = "postgres" ]; then
    if [ "$BUNDLED_POSTGRES" = true ]; then
      compose_cmd exec -T -e "PGPASSWORD=${PG_PASSWORD}" "$PG_SERVICE" \
        pg_dump -Fc -U "$PG_USER" -d "$PG_DATABASE" > "${BACKUP_DIR}/archer.pgdump"
    else
      "$PG_DUMP_BIN" -Fc -f "${BACKUP_DIR}/archer.pgdump" "$DATABASE_URL"
    fi
    if [ -n "$DATA_DIR" ]; then
      if [ -f "${DATA_DIR}/storage_dek" ]; then
        cp "${DATA_DIR}/storage_dek" "${BACKUP_DIR}/storage_dek"
      fi
    else
      "$DOCKER_BIN" run --rm \
        -v "${DATA_VOLUME}:/src:ro" \
        -v "${BACKUP_DIR}:/dst" \
        alpine:3.20 sh -c '[ -f /src/storage_dek ] && cp /src/storage_dek /dst/storage_dek || true'
    fi
  else
    if [ -n "$DATA_DIR" ]; then
      if [ -f "${DATA_DIR}/archer/archer.db" ]; then
        mkdir -p "${BACKUP_DIR}/archer"
        for f in archer.db archer.db-wal archer.db-shm; do
          if [ -f "${DATA_DIR}/archer/${f}" ]; then
            cp "${DATA_DIR}/archer/${f}" "${BACKUP_DIR}/archer/${f}"
          fi
        done
      else
        for f in archer.db archer.db-wal archer.db-shm; do
          if [ -f "${DATA_DIR}/${f}" ]; then
            cp "${DATA_DIR}/${f}" "${BACKUP_DIR}/${f}"
          fi
        done
      fi
      if [ -f "${DATA_DIR}/storage_dek" ]; then
        cp "${DATA_DIR}/storage_dek" "${BACKUP_DIR}/storage_dek"
      fi
    else
      "$DOCKER_BIN" run --rm \
        -v "${DATA_VOLUME}:/src:ro" \
        -v "${BACKUP_DIR}:/dst" \
        alpine:3.20 sh -c 'if [ -f /src/archer/archer.db ]; then mkdir -p /dst/archer; for f in archer.db archer.db-wal archer.db-shm; do [ -f "/src/archer/$f" ] && cp "/src/archer/$f" "/dst/archer/$f"; done; else for f in archer.db archer.db-wal archer.db-shm; do [ -f "/src/$f" ] && cp "/src/$f" "/dst/$f"; done; fi; [ -f /src/storage_dek ] && cp /src/storage_dek /dst/storage_dek || true'
    fi
  fi
  cat > "${BACKUP_DIR}/snapshot.meta" <<EOF
previousVersion=${PREVIOUS_VERSION}
previousImage=${PREVIOUS_IMAGE}
dbBackend=${DB_BACKEND}
createdAt=$(utc_now)
EOF
fi
add_condition "BackedUp" "True" "SnapshotCreated" "Saved ${DB_BACKEND} snapshot and config in ${BACKUP_DIR}"

# ---------------------------------------------------------------------------
# Rollback routine (Step 7b)
# ---------------------------------------------------------------------------
perform_rollback() {
  local reason="$1"
  local detail="$2"
  log_err "Triggering automatic rollback (${reason}): ${detail}"
  compose_cmd stop archer >/dev/null 2>&1 || true

  if [ "$DB_BACKEND" = "postgres" ]; then
    if [ "$BUNDLED_POSTGRES" = true ]; then
      compose_cmd exec -T -e "PGPASSWORD=${PG_PASSWORD}" "$PG_SERVICE" \
        pg_restore --clean --if-exists -U "$PG_USER" -d "$PG_DATABASE" < "${BACKUP_DIR}/archer.pgdump"
    else
      "$PG_RESTORE_BIN" --clean --if-exists -d "$DATABASE_URL" "${BACKUP_DIR}/archer.pgdump"
    fi
    if [ -f "${BACKUP_DIR}/storage_dek" ]; then
      if [ -n "$DATA_DIR" ]; then
        cp "${BACKUP_DIR}/storage_dek" "${DATA_DIR}/storage_dek"
      else
        "$DOCKER_BIN" run --rm \
          -v "${DATA_VOLUME}:/dst" \
          -v "${BACKUP_DIR}:/src:ro" \
          alpine:3.20 sh -c '[ -f /src/storage_dek ] && cp /src/storage_dek /dst/storage_dek || true'
      fi
    fi
  else
    if [ -n "$DATA_DIR" ]; then
      if [ -f "${BACKUP_DIR}/archer/archer.db" ]; then
        mkdir -p "${DATA_DIR}/archer"
        rm -f "${DATA_DIR}/archer/archer.db" "${DATA_DIR}/archer/archer.db-wal" "${DATA_DIR}/archer/archer.db-shm"
        for f in archer.db archer.db-wal archer.db-shm; do
          if [ -f "${BACKUP_DIR}/archer/${f}" ]; then
            cp "${BACKUP_DIR}/archer/${f}" "${DATA_DIR}/archer/${f}"
          fi
        done
      elif [ -f "${BACKUP_DIR}/archer.db" ]; then
        rm -f "${DATA_DIR}/archer.db" "${DATA_DIR}/archer.db-wal" "${DATA_DIR}/archer.db-shm"
        for f in archer.db archer.db-wal archer.db-shm; do
          if [ -f "${BACKUP_DIR}/${f}" ]; then
            cp "${BACKUP_DIR}/${f}" "${DATA_DIR}/${f}"
          fi
        done
      fi
      if [ -f "${BACKUP_DIR}/storage_dek" ]; then
        cp "${BACKUP_DIR}/storage_dek" "${DATA_DIR}/storage_dek"
      fi
    else
      "$DOCKER_BIN" run --rm \
        -v "${DATA_VOLUME}:/dst" \
        -v "${BACKUP_DIR}:/src:ro" \
        alpine:3.20 sh -c 'if [ -f /src/archer/archer.db ]; then mkdir -p /dst/archer; rm -f /dst/archer/archer.db /dst/archer/archer.db-wal /dst/archer/archer.db-shm; for f in archer.db archer.db-wal archer.db-shm; do [ -f "/src/archer/$f" ] && cp "/src/archer/$f" "/dst/archer/$f"; done; elif [ -f /src/archer.db ]; then rm -f /dst/archer.db /dst/archer.db-wal /dst/archer.db-shm; for f in archer.db archer.db-wal archer.db-shm; do [ -f "/src/$f" ] && cp "/src/$f" "/dst/$f"; done; fi; [ -f /src/storage_dek ] && cp /src/storage_dek /dst/storage_dek || true'
    fi
  fi

  if [ -f "${BACKUP_DIR}/.env.bak" ]; then
    restore_env_atomic "${BACKUP_DIR}/.env.bak"
  fi

  compose_cmd up -d archer

  local rb_deadline=$(( $(date +%s) + HEALTH_TIMEOUT ))
  local rb_healthy=false
  while true; do
    if api_request GET "/health" >/dev/null 2>&1; then
      rb_healthy=true
      break
    fi
    if [ "$(date +%s)" -ge "$rb_deadline" ]; then
      break
    fi
    sleep "$POLL_INTERVAL"
  done

  add_condition "Healthy" "False" "$reason" "$detail"
  if [ "$rb_healthy" = true ]; then
    add_condition "RolledBack" "True" "Restored" "Restored previous image and ${DB_BACKEND} snapshot cleanly"
  else
    add_condition "RolledBack" "False" "RollbackUnhealthy" "Restored snapshot but rollback container did not become healthy"
  fi
  patch_upgrade_status "RolledBack" "" "$BACKUP_DIR"
  exit 1
}

# ---------------------------------------------------------------------------
# Step 5: Atomic .env Update & Recreate
# ---------------------------------------------------------------------------
log_info "Step 5/7 Atomically updating ${ENV_FILE} and starting archer (${TARGET_VERSION})"
update_env_atomic "$TARGET_VERSION" "$TARGET_IMAGE"
if ! compose_cmd up -d archer; then
  perform_rollback "RecreateFailed" "docker compose up -d archer failed"
fi

# ---------------------------------------------------------------------------
# Step 6: Health & Version Gate
# ---------------------------------------------------------------------------
log_info "Step 6/7 Polling /health and /api/version === ${TARGET_VERSION} (timeout=${HEALTH_TIMEOUT}s)"
health_deadline=$(( $(date +%s) + HEALTH_TIMEOUT ))
observed_version=""
healthy_ok=false
while true; do
  if api_request GET "/health" >/dev/null 2>&1; then
    if ver_resp=$(api_request GET "/api/version" 2>/dev/null); then
      observed_version=$(json_string_field "$ver_resp" "version")
      if [ "$observed_version" = "$TARGET_VERSION" ]; then
        healthy_ok=true
        break
      fi
    fi
  fi
  if [ "$(date +%s)" -ge "$health_deadline" ]; then
    break
  fi
  sleep "$POLL_INTERVAL"
done

if [ "$healthy_ok" != true ]; then
  if [ -n "$observed_version" ] && [ "$observed_version" != "$TARGET_VERSION" ]; then
    perform_rollback "VersionMismatch" "Expected version ${TARGET_VERSION}, observed ${observed_version}"
  else
    perform_rollback "HealthTimeout" "Container failed /health before ${HEALTH_TIMEOUT}s deadline"
  fi
fi

# ---------------------------------------------------------------------------
# Step 7a: Commit
# ---------------------------------------------------------------------------
log_info "Step 7/7 Upgrade verified healthy on version ${TARGET_VERSION}; committing Complete"
add_condition "Healthy" "True" "VersionConfirmed" "Container healthy on version ${TARGET_VERSION}"
patch_upgrade_status "Complete" "$TARGET_VERSION" "$BACKUP_DIR"
exit 0
