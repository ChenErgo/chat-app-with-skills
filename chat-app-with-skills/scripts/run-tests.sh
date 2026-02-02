#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

pushd "$PROJECT_ROOT/backend" >/dev/null
mvn -B test
popd >/dev/null

pushd "$PROJECT_ROOT/flutter" >/dev/null
flutter pub get
flutter analyze
flutter test
popd >/dev/null
