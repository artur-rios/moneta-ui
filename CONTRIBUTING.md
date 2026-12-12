# Contributing

How work reaches this repository. The process across Moneta's repositories, its issue statuses and stage gates, is
the [Development Workflow Document](https://git.techcraftsmen.net/artur-rios/moneta-docs/src/branch/develop/docs/requirements/Development%20Workflow%20Document.md); how tests are written is the
[Testing Specification Document](https://git.techcraftsmen.net/artur-rios/moneta-docs/src/branch/develop/docs/requirements/Testing%20Specification%20Document.md).

## Prerequisites

- Flutter 3.50.1 (`ci/flutter-env.sh`).
- Chrome, for `flutter run -d chrome`; the integration journeys run through `ci-check integration` or with
  `CHROME_BINARY` and `CHROMEDRIVER` set (`ci/integration.sh`).

## Structure

Each feature under `lib/features/<feature>/` keeps its three layers apart: `domain/` (its models and the interfaces
of its repositories, plain Dart), `data/` (the repositories over the generated client, and the bridges to the
payment companies' browser libraries) and `presentation/` (its Riverpod providers, screens and widgets). A feature
reaches another only through `lib/shared/`.

## Format, analyze and test

```bash
dart format lib test integration_test test_driver tool
flutter analyze
flutter test
```

- Write the failing test first, then the code.
- Name tests by what they show: `given …, when …, then …`.
- Unit and widget tests go under `test/`, mirroring `lib/`; journeys under `integration_test/`, against a stubbed
  API.
- Every user-facing string goes in `l10n/app_en.arb` and `l10n/app_pt.arb`; `flutter pub get` regenerates
  `lib/app/l10n`, which is committed.

## Branches and pull requests

```
feature/<name> ─┐
fix/<name> ─────┴─▶ develop ──▶ release/x.y.z ──▶ main  (tag vx.y.z)
```

- `develop` and `main` are protected. Work branches from `develop` as `feature/uc-##-use-case-name`,
  `feature/<topic>` or `fix/<topic>`, and arrives through a pull request into `develop`.
- A pull request says what changes and why, how it was tested, and what the owner must do after merging.
- Jenkins runs every check of `yggdrasil.yml` and posts it as a commit status.
- The owner reviews and merges with a merge commit. A pull request that changes `yggdrasil.yml` is merged by the
  owner.
- Every use case has one issue, in moneta-docs, which holds the backlog. Its pull request here references it
  (`artur-rios/moneta-docs#<n>`); the owner closes it once every pull request of the use case is merged.

## Commits and the changelog

- Commit messages are lowercase [Conventional Commits](https://www.conventionalcommits.org/) (`feat`, `fix`,
  `docs`, `chore`, `build`, `test`, `refactor`).
- The subject is at most 50 characters in the imperative, followed by a blank line and a body wrapped at 72 that
  says why.
- Every change a client or an operator would notice goes under `## [Unreleased]` in [CHANGELOG.md](CHANGELOG.md),
  in the pull request that makes it.

## Versioning and releases

The web app follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html). Its public surface is its addresses
(the links in emails and the payment companies' returns lead to them) and its build settings.

- Major: a change that breaks it.
- Minor: a backwards-compatible addition.
- Patch: a fix.

The version is `version` in `pubspec.yaml`.

1. On `develop`, through a normal pull request, rename `## [Unreleased]` to `## [x.y.z] - <yyyy-mm-dd>` above a
   fresh `## [Unreleased]`, and set `version` in `pubspec.yaml` to match.
2. Push `release/x.y.z` from `develop`. Jenkins deploys it to homologation.
3. Open its pull request into `main`.
4. With every check green, Jenkins waits for the owner's approval, deploys to production, merges and tags `vx.y.z`.

Releases, merges into `main` and tags are never made by hand.
