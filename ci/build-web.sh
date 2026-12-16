#!/usr/bin/env bash
# The `build-web` check (IR-18): a change that breaks the web build (a new plugin, a conditional-import slip) is seen
# on the pull request, not when the image is built for a deployment. No API address is supplied on purpose: the
# default keeps a deployment's address out of a public build log.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
# shellcheck source=ci/flutter-env.sh
source ci/flutter-env.sh

flutter pub get
flutter build web --release --no-web-resources-cdn
# The public home page, as the Dockerfile writes it, so this check covers its generator.
dart run tool/build_static_pages.dart build/web
