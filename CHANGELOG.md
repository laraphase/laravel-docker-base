# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

## [1.0.0] - 2026-02-23

### Added
- Multi-stage Dockerfile based on `debian:bookworm-slim` with PHP 8.5 from the Ondřej Surý repository.
- PHP extensions: `pdo_mysql`, `pdo_pgsql`, `redis`, `mbstring`, `xml`, `curl`, `zip`, `gd`, `opcache`, `igbinary`.
- Composer 2 copied from the official upstream image.
- Custom PHP-FPM worker pool configuration (`conf.d/php-fpm.conf`) tuned for Laravel.
- OPcache + JIT configuration (`conf.d/opcache.ini`) optimised for PHP 8.5 production workloads.
- GitHub Actions CI/CD pipeline (`.github/workflows/build-and-push.yml`) that:
  - Builds on pushes to `main` and on semantic version tags.
  - Publishes to `ghcr.io/laraphase/laravel-docker-base` with `latest`, semver, and `sha-*` tags.
  - Uses GitHub Actions cache for fast incremental builds.
  - Supports multi-platform images (`linux/amd64`, `linux/arm64`).
- `docker-compose.yml` for local development with PHP-FPM and Nginx.
- `.dockerignore` to exclude unnecessary files from the build context.
- `README.md`, `SETUP.md`, `USAGE.md` documentation.

[Unreleased]: https://github.com/laraphase/laravel-docker-base/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/laraphase/laravel-docker-base/releases/tag/v1.0.0
