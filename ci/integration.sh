#!/usr/bin/env bash
# The `integration` check (IR-18, Testing Specification §5): the journeys under integration_test/, run by
# `flutter drive` in headless Chrome against a stubbed API. yggdrasil.yml runs it as root in the Flutter image, which
# has no browser, so Chrome for Testing and its chromedriver are fetched here, pinned by version and checksum, and the
# system libraries Chrome lists in its own deb.deps are installed with apt. On a machine of your own, run it through
# `ci-check integration`, or set CHROME_BINARY and CHROMEDRIVER to a Chrome and a matching chromedriver to skip the
# fetch.
#
# Renovate does not follow these pins. To move them, take the version from
# https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions-with-downloads.json (Stable), and
# the sha256 of its linux64 chrome and chromedriver archives, which Google does not publish: download both and run
# sha256sum.
set -euo pipefail

CHROME_VERSION=159.0.8154.59
CHROME_SHA256=90a50ae501264dcba9ebacf3986475a8ca4fc42c455d06e431da85bea4cca423
CHROMEDRIVER_SHA256=2c0b1f0fb3d0cbbdbb53616616c28826126e50edf83ef6f52f2688278f8c5c17
CHROMEDRIVER_PORT=4444

cd "$(dirname "${BASH_SOURCE[0]}")/.."
# shellcheck source=ci/flutter-env.sh
source ci/flutter-env.sh

work=$(mktemp -d)
driver_pid=""
# shellcheck disable=SC2329 # run by the trap below
cleanup() {
  if [ -n "$driver_pid" ]; then kill "$driver_pid" 2>/dev/null || true; fi
  rm -rf "$work"
}
trap cleanup EXIT

fetch() { # <url> <sha256> <file>
  curl --fail --silent --show-error --location --retry 3 -o "$3" "$1"
  echo "$2  $3" | sha256sum --check --strict -
}

if [ -z "${CHROME_BINARY:-}" ] || [ -z "${CHROMEDRIVER:-}" ]; then
  base="https://storage.googleapis.com/chrome-for-testing-public/$CHROME_VERSION/linux64"
  echo "ci/integration.sh: fetching Chrome for Testing $CHROME_VERSION"
  fetch "$base/chrome-linux64.zip" "$CHROME_SHA256" "$work/chrome.zip"
  fetch "$base/chromedriver-linux64.zip" "$CHROMEDRIVER_SHA256" "$work/chromedriver.zip"
  unzip -q "$work/chrome.zip" -d "$work"
  unzip -q "$work/chromedriver.zip" -d "$work"
  # Chrome's own list of the packages it needs, as Debian dependencies: `apt-get satisfy` reads them as written, and
  # Ubuntu's renamed (t64) libraries provide the old names.
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get satisfy -y -qq --no-install-recommends "$(paste -sd, "$work/chrome-linux64/deb.deps")" >/dev/null
  CHROME_BINARY="$work/chrome-linux64/chrome"
  CHROMEDRIVER="$work/chromedriver-linux64/chromedriver"
fi

"$CHROMEDRIVER" --port="$CHROMEDRIVER_PORT" >"$work/chromedriver.log" 2>&1 &
driver_pid=$!
for _ in $(seq 50); do
  if curl --silent --fail "http://127.0.0.1:$CHROMEDRIVER_PORT/status" >/dev/null; then break; fi
  sleep 0.2
done

flutter pub get
status=0
for target in integration_test/*_test.dart; do
  echo "== $target"
  flutter drive --driver=test_driver/integration_test.dart --target="$target" \
    -d web-server --browser-name=chrome --chrome-binary="$CHROME_BINARY" \
    --driver-port="$CHROMEDRIVER_PORT" --headless || status=1
done
[ "$status" -eq 0 ] || cat "$work/chromedriver.log"
exit "$status"
