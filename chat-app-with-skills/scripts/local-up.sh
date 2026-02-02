#!/usr/bin/env bash
set -euo pipefail

compose_cmd="docker compose"
if ! docker compose version >/dev/null 2>&1; then
  compose_cmd="docker-compose"
fi

$compose_cmd up -d

echo "Containers started."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if "$SCRIPT_DIR/bootstrap_db.sh"; then
  echo "Database schema applied."
else
  echo "Database bootstrap failed. Please run scripts/bootstrap_db.sh manually." >&2
fi

cat <<'MSG'

Next steps:
- Backend: ./gradlew bootRun (in backend/)
- Flutter: flutter run (in flutter/)
MSG
