# USAGE.md – Using the Base Image in Laravel Projects

This guide walks through using `ghcr.io/laraphase/laravel-docker-base` as the foundation for your own Laravel application Docker image.

---

## 1. Minimal application Dockerfile

```dockerfile
FROM ghcr.io/laraphase/laravel-docker-base:latest

# Copy application code (owned by www-data)
COPY --chown=www-data:www-data . /var/www/html

# Install production dependencies
RUN composer install \
        --no-dev \
        --optimize-autoloader \
        --no-interaction \
        --prefer-dist

# Cache Laravel bootstrap files
RUN php artisan config:cache \
 && php artisan route:cache \
 && php artisan view:cache
```

Build and run:

```bash
docker build -t my-laravel-app .
docker run -p 9000:9000 my-laravel-app
```

---

## 2. Docker Compose – local development

```yaml
services:
  app:
    build: .
    volumes:
      - .:/var/www/html
    environment:
      APP_ENV: local
      APP_DEBUG: "true"
      DB_CONNECTION: mysql
      DB_HOST: db
      DB_PORT: 3306
      DB_DATABASE: laravel
      DB_USERNAME: laravel
      DB_PASSWORD: secret
    depends_on:
      - db
      - redis

  nginx:
    image: nginx:alpine
    ports:
      - "8080:80"
    volumes:
      - .:/var/www/html:ro
      - ./nginx.conf:/etc/nginx/conf.d/default.conf:ro
    depends_on:
      - app

  db:
    image: mysql:8.4
    environment:
      MYSQL_DATABASE: laravel
      MYSQL_USER: laravel
      MYSQL_PASSWORD: secret
      MYSQL_ROOT_PASSWORD: root_secret
    volumes:
      - db_data:/var/lib/mysql

  redis:
    image: redis:7-alpine
    command: redis-server --save 60 1 --loglevel warning

volumes:
  db_data:
```

---

## 3. Docker Compose – production

```yaml
services:
  app:
    image: ghcr.io/my-org/my-laravel-app:latest
    restart: unless-stopped
    environment:
      APP_ENV: production
      APP_DEBUG: "false"
      APP_KEY: "${APP_KEY}"
      DB_CONNECTION: pgsql
      DB_HOST: db
      DB_PORT: 5432
      DB_DATABASE: "${DB_DATABASE}"
      DB_USERNAME: "${DB_USERNAME}"
      DB_PASSWORD: "${DB_PASSWORD}"
      REDIS_HOST: redis
      CACHE_DRIVER: redis
      QUEUE_CONNECTION: redis
      SESSION_DRIVER: redis
    depends_on:
      - db
      - redis

  nginx:
    image: nginx:alpine
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/conf.d/default.conf:ro
      - /etc/letsencrypt:/etc/letsencrypt:ro
    depends_on:
      - app

  db:
    image: postgres:16-alpine
    restart: unless-stopped
    environment:
      POSTGRES_DB: "${DB_DATABASE}"
      POSTGRES_USER: "${DB_USERNAME}"
      POSTGRES_PASSWORD: "${DB_PASSWORD}"
    volumes:
      - db_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    restart: unless-stopped
    command: redis-server --save 60 1 --loglevel warning
    volumes:
      - redis_data:/data

volumes:
  db_data:
  redis_data:
```

---

## 4. Environment variables

| Variable | Default | Description |
|----------|---------|-------------|
| `APP_ENV` | `production` | Laravel environment |
| `APP_KEY` | *(required)* | 32-character encryption key |
| `APP_DEBUG` | `false` | Enable debug output |
| `DB_CONNECTION` | `mysql` | Database driver |
| `DB_HOST` | `127.0.0.1` | Database host |
| `DB_PORT` | `3306` | Database port |
| `DB_DATABASE` | `laravel` | Database name |
| `DB_USERNAME` | `root` | Database user |
| `DB_PASSWORD` | *(empty)* | Database password |
| `REDIS_HOST` | `127.0.0.1` | Redis host |
| `CACHE_DRIVER` | `file` | Cache backend |
| `QUEUE_CONNECTION` | `sync` | Queue driver |
| `SESSION_DRIVER` | `file` | Session backend |

---

## 5. Best practices for production

- **Never** run migrations automatically on container start; use a separate init container or a pre-deploy hook.
- Pin the base image to a specific SHA or semver tag (e.g. `ghcr.io/laraphase/laravel-docker-base:v1.0.0`) for reproducible builds.
- Store secrets in environment variables or a secrets manager—never bake them into the image.
- Enable `opcache.validate_timestamps = 0` (default in this image) to prevent OPcache from stat-ing files on each request.
- Use a CDN or Nginx to serve static assets; PHP-FPM should only handle dynamic requests.

---

## 6. Troubleshooting

### PHP-FPM does not start
Run the configuration test inside the container:
```bash
docker run --rm ghcr.io/laraphase/laravel-docker-base:latest php-fpm8.5 -t
```

### Permission denied on `/var/www/html`
Ensure files are copied with `--chown=www-data:www-data` in your `COPY` instruction.

### Missing PHP extension
Open an issue or install the extension in your own Dockerfile:
```dockerfile
FROM ghcr.io/laraphase/laravel-docker-base:latest
USER root
RUN apt-get update && apt-get install -y php8.5-intl && apt-get clean
USER www-data
```

### Artisan commands fail with "key not set"
Generate an application key and pass it via `APP_KEY`:
```bash
php artisan key:generate --show   # run locally, then set in .env / secrets
```
