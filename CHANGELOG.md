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
- Sign-in through Heimdall, with two-step verification and recovery codes, for members and the platform admin
  (UC-01): the session is kept in secure storage, sent with every API call, and ended when it expires or the API
  refuses it.
- Platform → Seller invitations (UC-01, moneta-docs#2): the platform admin invites an address, sees each
  invitation's state and whether its email went, revokes an open one, and can revoke and resend when the address
  already has one.
