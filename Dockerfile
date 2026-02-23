# syntax=docker/dockerfile:1

###############################################################################
# Stage 1: builder – install build-time deps and compile PHP extensions
###############################################################################
FROM debian:bookworm-slim AS builder

ARG DEBIAN_FRONTEND=noninteractive

# Add Ondřej Surý PHP repository
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        gnupg \
        lsb-release \
    && curl -sSLo /usr/share/keyrings/deb.sury.org-php.gpg \
        https://packages.sury.org/php/apt.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/deb.sury.org-php.gpg] https://packages.sury.org/php/ bookworm main" \
        > /etc/apt/sources.list.d/php.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        # PHP 8.5 and extensions
        php8.5-cli \
        php8.5-fpm \
        php8.5-common \
        php8.5-pdo-mysql \
        php8.5-pdo-pgsql \
        php8.5-redis \
        php8.5-mbstring \
        php8.5-xml \
        php8.5-curl \
        php8.5-zip \
        php8.5-gd \
        php8.5-opcache \
        php8.5-igbinary \
        # Build utilities
        unzip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install Composer from official image
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

###############################################################################
# Stage 2: final – lean production image
###############################################################################
FROM debian:bookworm-slim

LABEL org.opencontainers.image.title="Laravel Docker Base" \
      org.opencontainers.image.description="Production-ready PHP 8.5 base image for Laravel 12.x applications" \
      org.opencontainers.image.url="https://github.com/laraphase/laravel-docker-base" \
      org.opencontainers.image.source="https://github.com/laraphase/laravel-docker-base" \
      org.opencontainers.image.vendor="laraphase" \
      org.opencontainers.image.licenses="MIT"

ARG DEBIAN_FRONTEND=noninteractive

# Add the same PHP repository so runtime packages match builder
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        gnupg \
    && curl -sSLo /usr/share/keyrings/deb.sury.org-php.gpg \
        https://packages.sury.org/php/apt.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/deb.sury.org-php.gpg] https://packages.sury.org/php/ bookworm main" \
        > /etc/apt/sources.list.d/php.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        # Runtime PHP packages
        php8.5-cli \
        php8.5-fpm \
        php8.5-common \
        php8.5-pdo-mysql \
        php8.5-pdo-pgsql \
        php8.5-redis \
        php8.5-mbstring \
        php8.5-xml \
        php8.5-curl \
        php8.5-zip \
        php8.5-gd \
        php8.5-opcache \
        php8.5-igbinary \
        # Runtime utilities
        unzip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    # Remove temporary GPG setup packages
    && apt-get purge -y gnupg \
    && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*

# Copy Composer from builder
COPY --from=builder /usr/local/bin/composer /usr/local/bin/composer

# Copy custom PHP-FPM pool configuration
COPY conf.d/php-fpm.conf /etc/php/8.5/fpm/pool.d/www.conf

# Copy OPcache configuration
COPY conf.d/opcache.ini /etc/php/8.5/mods-available/opcache.ini

# Enable OPcache, configure PHP-FPM logging/daemonize, set up workdir
RUN phpenmod -v 8.5 opcache \
    && sed -i \
        -e 's|^;*error_log\s*=.*|error_log = /proc/self/fd/2|' \
        -e 's|^;*daemonize\s*=.*|daemonize = no|' \
        /etc/php/8.5/fpm/php-fpm.conf \
    && mkdir -p /var/www/html \
    && chown -R www-data:www-data /var/www/html

WORKDIR /var/www/html

# PHP-FPM runs on port 9000
EXPOSE 9000

# Health check: verify PHP-FPM is accepting connections
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD php-fpm8.5 -t || exit 1

# Run as non-root user
USER www-data

CMD ["php-fpm8.5", "-F"]
