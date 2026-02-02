#!/usr/bin/env bash
set -euo pipefail

compose_cmd="docker compose"
if ! docker compose version >/dev/null 2>&1; then
  compose_cmd="docker-compose"
fi

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCHEMA_FILE="$PROJECT_ROOT/DB_SCHEMA.sql"

DB_HOST=${DB_HOST:-127.0.0.1}
DB_PORT=${DB_PORT:-3306}
DB_USER=${DB_USER:-root}
DB_PASS=${DB_PASS:-root}
DB_NAME=${DB_NAME:-chat}

container_id=$($compose_cmd ps -q mysql)
if [ -z "$container_id" ]; then
  echo "MySQL container not found. Run scripts/local-up.sh first." >&2
  exit 1
fi

if [ ! -f "$SCHEMA_FILE" ]; then
  echo "Schema file not found: $SCHEMA_FILE" >&2
  exit 1
fi

echo "Applying schema to ${DB_USER}@${DB_HOST}:${DB_PORT}/${DB_NAME}..."

docker exec -i "$container_id" mysql \
  -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" \
  < "$SCHEMA_FILE"

echo "Done."
