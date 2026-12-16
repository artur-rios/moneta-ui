# Moneta UI

The web app of [Moneta](https://git.techcraftsmen.net/artur-rios/moneta-docs): the checkout a seller's customers pay
on, the customer area where they manage their subscriptions and payment methods, and the seller area where sellers
run their payment accounts, catalogue, customers and reports. It talks to
[moneta-api](https://git.techcraftsmen.net/artur-rios/moneta-api) through a client generated from its OpenAPI
document.

The requirements, use cases and operations of the whole product live in [moneta-docs](https://git.techcraftsmen.net/artur-rios/moneta-docs/src/branch/develop/docs/requirements); this repository's part
is the web app.

- Flutter 3.50.1 for the web (an Android build comes later from the same code), Riverpod, go_router, dio and
  retrofit.
- Portuguese (Brazil) and English, responsive from a phone to a desktop.
- Money arrives in minor units and is shown exactly; it never passes through floating point.

## Layout

```
lib/
├── app/             startup, routing, theme, localization (generated into app/l10n from l10n/)
├── features/        one folder per feature, each split into data/, domain/ and presentation/
└── shared/          money and date formatting, the API client's providers
packages/moneta_api_client/   generated from api/moneta.json: never edited by hand
l10n/                         the Portuguese (Brazil) and English strings
integration_test/             the journeys, run in Chrome
docker/nginx.conf             the image's server, health check and Content Security Policy
```

## Configuration

One build setting, given with `--dart-define` (or the image's build argument): `MONETA_API_URL`, the API's root,
`http://localhost:8080` when not given. It is compiled into the page and readable by anyone. The payment
companies' public keys are not build settings: each seller's payment account sends its own to the checkout through
the API.

The image has one more, optional, build argument: `MONETA_DOCS_URL`, the documentation site's root, which the public
home page links to (`https://docs.artur-rios.tech/moneta-docs` when not given).

The public home page at `/` is static HTML in both languages, written after `flutter build web` by
`dart run tool/build_static_pages.dart build/web [<docs-url>]` from the app's translations; the app's own home is
`/home`. The image and the `build-web` check run it; `flutter run` doesn't, so there `/` opens sign-in.

## Build and test

Requires Flutter 3.50.1 (`ci/flutter-env.sh` pins it).

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --dart-define=MONETA_API_URL=http://localhost:8080
```

CI (Jenkins, through `yggdrasil.yml`) runs four checks, which also run on a machine of your own with
`ci-check <check>`:

- `analyze-and-test` (`ci/analyze-and-test.sh`): formatting, analysis, the committed localizations, and the unit
  and widget tests with coverage (no threshold).
- `api-client-drift` (`ci/api-client-drift.sh`): `packages/moneta_api_client` is what `api/moneta.json` generates.
- `integration` (`ci/integration.sh`): the journeys under `integration_test/`, by `flutter drive` in headless
  Chrome for Testing, which the script fetches pinned by version and checksum.
- `build-web` (`ci/build-web.sh`): the web build still compiles.

### The API client

`api/moneta.json` is a copy of moneta-api's `docs/openapi/moneta.json`. When the API's document changes, copy the
new one here and regenerate the client in the same pull request:

```bash
cp ../moneta-api/docs/openapi/moneta.json api/moneta.json
dart run tool/generate_api_client.dart
```

## The image

```bash
docker build -t moneta-ui --build-arg MONETA_API_URL=https://<moneta-api host> .
```

It serves the build from unprivileged nginx on port 8080 and answers `GET /healthz`. Its Content Security Policy
lets scripts and frames come only from Moneta, and, on the payment pages alone (addresses under `/checkout` and
`/customer`), from the sources Stripe documents for Stripe.js. A policy belongs to the document that loaded, so the
app reaches a payment page by a full page load, never by navigating to it from another page.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [CHANGELOG.md](CHANGELOG.md).

## License

[Artur Rios Attribution License](LICENSE).
