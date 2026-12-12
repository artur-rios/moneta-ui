#!/usr/bin/env bash
# The `analyze-and-test` check (IR-18): formatting, analysis, and the unit and widget tests with coverage. Coverage has
# no threshold, so it never fails the build; coverage/lcov.info is kept with the build (`archive` in yggdrasil.yml).
# Run from anywhere; it works from the repository's root.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
# shellcheck source=ci/flutter-env.sh
source ci/flutter-env.sh

flutter pub get
# The generated localizations are committed: `flutter pub get` regenerates them, and a difference means l10n/ changed
# without them.
git diff --exit-code -- lib/app/l10n
dart format --output=none --set-exit-if-changed lib test integration_test test_driver tool
flutter analyze
flutter test --coverage
