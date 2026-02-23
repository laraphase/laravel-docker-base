# laravel-docker-base

[![Build and Push Docker Image](https://github.com/laraphase/laravel-docker-base/actions/workflows/build-and-push.yml/badge.svg)](https://github.com/laraphase/laravel-docker-base/actions/workflows/build-and-push.yml)
[![GitHub Container Registry](https://img.shields.io/badge/ghcr.io-laraphase%2Flaravel--docker--base-blue)](https://github.com/laraphase/laravel-docker-base/pkgs/container/laravel-docker-base)

Production-ready **PHP 8.5** base Docker image for **Laravel 12.x** applications, published to the GitHub Container Registry.

---

## Quick start

```bash
docker pull ghcr.io/laraphase/laravel-docker-base:latest
```

---

## Using the image in your Laravel project

Create a `Dockerfile` in the root of your Laravel application:

```dockerfile
FROM ghcr.io/laraphase/laravel-docker-base:latest

# Copy application source
COPY --chown=www-data:www-data . /var/www/html

# Install Composer dependencies (production)
RUN composer install --no-dev --optimize-autoloader --no-interaction

# Cache Laravel config, routes, and views
RUN php artisan config:cache \
 && php artisan route:cache \
 && php artisan view:cache
```

---

## Tagging strategy

| Tag | Description |
|-----|-------------|
| `latest` | Built from every push to `main` |
| `v1.0.0` / `v1.0` / `v1` | Semantic version release |
| `sha-abc1234` | Immutable short commit SHA |

---

## Included PHP extensions

| Extension | Purpose |
|-----------|---------|
| `pdo_mysql` | PDO driver for MySQL / MariaDB |
| `pdo_pgsql` | PDO driver for PostgreSQL |
| `redis` | Redis caching / queues |
| `mbstring` | Multi-byte string handling |
| `xml` | XML parsing |
| `curl` | HTTP client |
| `json` | JSON encoding/decoding |
| `zip` | ZIP archive support |
| `gd` | Image processing |
| `opcache` | Bytecode cache + JIT |
| `igbinary` | Compact serialisation (Redis) |

---

## Security considerations

- PHP-FPM runs as the non-root `www-data` user.
- Only runtime packages are installed; build tools are not present in the final image.
- Composer is copied from the official upstream image, not installed from apt.
- The image is rebuilt automatically on every push to `main`, incorporating the latest Debian security patches.

---

## Support & contributing

Please open an issue or pull request on [GitHub](https://github.com/laraphase/laravel-docker-base).  
See [SETUP.md](SETUP.md) for local development instructions and [USAGE.md](USAGE.md) for detailed usage examples.
