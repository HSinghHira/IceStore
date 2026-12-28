# syntax=docker/dockerfile:1.7
#
# Garlic-Hub has no published image (upstream builds it from the repository).
# This follows upstream's own Dockerfile, with the release source downloaded
# instead of copied: PHP 8.4 with Apache, ImageMagick, ffmpeg and Ghostscript,
# Composer dependencies, and upstream's entrypoint, which makes this install's
# APP_SECRET and RSA and encryption keys in the data folder on the first
# start, runs the database migrations and starts cron and Apache.

ARG GARLIC_VERSION=1.3.0

# PHP 8.6 dropped PECL, which this build uses for imagick: stay on 8.4.
# auto-update: keep-minor
FROM php:8.4.29-apache
ARG GARLIC_VERSION

RUN apt-get update && apt-get install -y --no-install-recommends \
      libsqlite3-dev sqlite3 zip unzip libzip-dev libcurl4-openssl-dev libxml2-dev \
      libmagickwand-dev libicu-dev libonig-dev ghostscript ffmpeg cron \
      libapache2-mod-xsendfile \
 && rm -rf /var/lib/apt/lists/*
RUN docker-php-ext-install zip intl \
 && pecl install imagick && docker-php-ext-enable imagick
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

WORKDIR /var/www
ADD https://codeload.github.com/garlic-signage/garlic-hub/tar.gz/refs/tags/v${GARLIC_VERSION} /tmp/src.tgz
RUN tar -xzf /tmp/src.tgz -C /var/www --strip-components=1 && rm /tmp/src.tgz \
 && composer install --no-dev --no-scripts --no-autoloader \
 && composer dump-autoload --no-dev --optimize --classmap-authoritative \
 && cp dockerapp-configs/http.conf /etc/apache2/sites-available/000-default.conf \
 && cp dockerapp-configs/php.ini-custom /usr/local/etc/php/conf.d/docker-php-ext-custom.ini \
 && for d in /etc/ImageMagick-6 /etc/ImageMagick-7; do [ ! -d "$d" ] || cp dockerapp-configs/policy.xml "$d/policy.xml"; done \
 && cp dockerapp-configs/env.core /var/www/.env \
 && cp entrypoint.sh /usr/local/bin/entrypoint.sh && chmod +x /usr/local/bin/entrypoint.sh \
 && chown -R www-data:www-data /var/www \
 && a2enmod rewrite xsendfile headers

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="garlic-hub" \
      org.opencontainers.image.description="Garlic-Hub ${GARLIC_VERSION} built from the release source" \
      org.opencontainers.image.version="${GARLIC_VERSION}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
