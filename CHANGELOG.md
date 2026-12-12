# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The web app's foundation (moneta-docs#1): the feature folders, the API client generated from moneta-api's OpenAPI
  document, Portuguese (Brazil) and English, a responsive page frame, exact money and date formatting, and path
  addresses.
- Payment companies' browser libraries loaded on demand, over HTTPS and once per page.
- The web image, served by nginx with `/healthz` and a Content Security Policy that allows Stripe.js on the payment
  pages alone.
- The `analyze-and-test`, `api-client-drift`, `integration` and `build-web` CI checks.
