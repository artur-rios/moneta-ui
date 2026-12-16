# syntax=docker/dockerfile:1
# check=skip=FromPlatformFlagConstDisallowed
#
# The image of moneta-ui's web build (IR-17): static files behind unprivileged nginx on port 8080, answering /healthz.
#
#   docker build -t moneta-ui --build-arg MONETA_API_URL=https://moneta-api.example.com .
#
# MONETA_API_URL is compiled into main.dart.js and readable by anyone who loads the page. Never pass a secret as a
# build argument: the payment companies' public keys reach the checkout from the API, not from here.

# ---------------------------------------------------------------------------
# Build stage: a pinned Flutter SDK compiles the web bundle.
#
# The SDK comes from Flutter's official release archive rather than
# ghcr.io/cirruslabs/flutter, because that image publishes no tag for 3.50.1
# (its newest versioned tag is 3.44.0). The archive is x64-only, and the output
# is platform-independent static files, so this stage always runs as amd64.
# ---------------------------------------------------------------------------
FROM --platform=linux/amd64 debian:13.8-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0 AS build

# Keep in step with FLUTTER_VERSION and FLUTTER_SHA256 in ci/flutter-env.sh. FLUTTER_SHA256 is the
# archive's checksum from
# https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json;
# override it together with FLUTTER_VERSION (Renovate bumps the version, not the checksum).
# renovate: datasource=github-tags depName=flutter/flutter versioning=regex:^(?<major>\d+)\.(?<minor>\d+)\.(?<patch>\d+)$
ARG FLUTTER_VERSION=3.50.1
ARG FLUTTER_SHA256=4ad17fc8462fbcef2ba19ff4a78c0a16b7147fde1add8578e267ea62cdb92678

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --create-home --shell /bin/bash flutter \
 && install -d -o flutter -g flutter /opt/flutter

USER flutter
ENV CI=true \
    FLUTTER_ROOT=/opt/flutter \
    PUB_CACHE=/home/flutter/.pub-cache \
    PATH=/opt/flutter/bin:/opt/flutter/bin/cache/dart-sdk/bin:$PATH

RUN curl --fail --silent --show-error --location --retry 3 -o /tmp/flutter.tar.xz \
      "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
 && echo "$FLUTTER_SHA256  /tmp/flutter.tar.xz" | sha256sum -c - \
 && tar -xJf /tmp/flutter.tar.xz -C /opt \
 && rm /tmp/flutter.tar.xz \
 && flutter config --no-analytics --no-cli-animations \
 && dart --disable-analytics \
 && flutter precache --web \
 && flutter --version

WORKDIR /home/flutter/app

# Dependencies first, so source-only changes reuse the resolved packages.
COPY --chown=flutter:flutter pubspec.yaml pubspec.lock ./
COPY --chown=flutter:flutter packages/moneta_api_client/pubspec.yaml packages/moneta_api_client/
RUN flutter pub get --enforce-lockfile

COPY --chown=flutter:flutter . .

# The API's root, read by lib/app/config.dart. Required: the app's default is a local API.
ARG MONETA_API_URL

# The Content Security Policy in docker/nginx.conf lets the page connect to the API's origin, taken from the same
# argument. Only an absolute http(s) URL with a plain host name yields one, so nothing else can reach the
# configuration; anything else fails the build here, before compiling.
RUN api_origin="$(printf '%s' "$MONETA_API_URL" \
      | sed -nE 's#^(https?://[A-Za-z0-9.-]+(:[0-9]+)?)(/[^[:space:]]*)?$#\1#p')"; \
    if [ -z "$api_origin" ]; then \
      echo "MONETA_API_URL must be an absolute http(s) URL" >&2; exit 1; \
    fi; \
    sed "s#@MONETA_API_ORIGIN@#${api_origin}#g" docker/nginx.conf > /home/flutter/nginx.conf

# --no-web-resources-cdn bundles CanvasKit and Roboto into build/web, so the page loads its engine from 'self'.
RUN flutter build web --release --no-web-resources-cdn --dart-define=MONETA_API_URL=${MONETA_API_URL}

# The public home page at / (IR-28), static HTML from the app's translations (tool/build_static_pages.dart). Its
# documentation links point at MONETA_DOCS_URL, the documentation site's root.
ARG MONETA_DOCS_URL=https://docs.artur-rios.tech/moneta-docs
RUN dart run tool/build_static_pages.dart build/web "$MONETA_DOCS_URL"

# ---------------------------------------------------------------------------
# Runtime stage: static files behind unprivileged nginx on port 8080.
# ---------------------------------------------------------------------------
FROM nginxinc/nginx-unprivileged:1.31.7-alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e

COPY --from=build /home/flutter/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /home/flutter/app/build/web /usr/share/nginx/html

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
