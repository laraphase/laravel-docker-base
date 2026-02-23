# SETUP.md – Local Development & Contributing

This guide explains how to build and test the `laravel-docker-base` image on your local machine and how to contribute changes.

---

## Prerequisites

| Tool | Minimum version |
|------|----------------|
| Docker | 24.x |
| Docker Buildx | bundled with Docker Desktop / Docker Engine 23+ |
| Git | 2.x |

---

## Clone the repository

```bash
git clone https://github.com/laraphase/laravel-docker-base.git
cd laravel-docker-base
```

---

## Build the image locally

```bash
# Single-platform build (faster for local testing)
docker build -t laravel-docker-base:local .

# Multi-platform build (mirrors CI)
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t laravel-docker-base:local \
  --load \
  .
```

---

## Verify the image

```bash
# Print PHP version
docker run --rm laravel-docker-base:local php -v

# List loaded extensions
docker run --rm laravel-docker-base:local php -m

# Confirm PHP-FPM configuration is valid
docker run --rm laravel-docker-base:local php-fpm8.5 -t
```

---

## Run with Docker Compose (local development)

The repository ships a `docker-compose.yml` that starts a PHP-FPM container alongside an Nginx reverse proxy.

```bash
# Start services in the foreground
docker compose up

# Start in the background
docker compose up -d

# Tail logs
docker compose logs -f

# Stop and remove containers
docker compose down
```

Visit `http://localhost:8080` to access the application.

---

## Project structure

```
.
├── conf.d/
│   ├── opcache.ini      # OPcache tuning
│   └── php-fpm.conf     # PHP-FPM worker pool configuration
├── .github/
│   └── workflows/
│       └── build-and-push.yml   # CI/CD pipeline
├── Dockerfile
├── docker-compose.yml
├── .dockerignore
├── README.md
├── SETUP.md             # ← you are here
├── USAGE.md
└── CHANGELOG.md
```

---

## Contributing

1. Fork the repository and create a feature branch.
2. Make your changes and test them locally (see above).
3. Run `docker build --no-cache -t laravel-docker-base:test .` to verify a clean build.
4. Open a pull request describing your change and why it is needed.

All contributions are welcome, including:
- Adding new PHP extensions.
- Updating configuration defaults.
- Improving documentation.
- Reporting and fixing bugs.
