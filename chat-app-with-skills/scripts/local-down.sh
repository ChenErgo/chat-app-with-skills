#!/usr/bin/env bash
set -euo pipefail

compose_cmd="docker compose"
if ! docker compose version >/dev/null 2>&1; then
  compose_cmd="docker-compose"
fi

$compose_cmd down

echo "Containers stopped."
