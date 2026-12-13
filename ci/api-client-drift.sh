#!/usr/bin/env bash
# The `api-client-drift` check (IR-18): regenerate packages/moneta_api_client from api/moneta.json, the committed copy
# of moneta-api's OpenAPI document, and fail if that differs from what is committed. The generation is deterministic
# (generate, build, format), so a clean run reproduces the committed tree exactly.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
# shellcheck source=ci/flutter-env.sh
source ci/flutter-env.sh

flutter pub get
dart run tool/generate_api_client.dart
git diff --exit-code -- packages/moneta_api_client
# A file the generator adds and nobody committed is drift too.
untracked=$(git ls-files --others --exclude-standard -- packages/moneta_api_client)
if [ -n "$untracked" ]; then
  echo "ci/api-client-drift.sh: generated files not committed:" >&2
  echo "$untracked" >&2
  exit 1
fi
