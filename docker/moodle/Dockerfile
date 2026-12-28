# syntax=docker/dockerfile:1.7
#
# Moodle, as upstream ships it, plus:
#   - PostgreSQL 17 (Debian's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that runs PostgreSQL inside and Moodle's cron every minute, writes config.php from the app settings, and on the first start installs Moodle with an admin password made for this install (kept in /data).
#
# The daily bumper (update-upstream.yml) moves the tag below.

# auto-update: keep-minor (Moodle 5.3 supports PHP 8.3 and 8.4)
FROM php:8.4.29-apache-trixie

USER 0:0
RUN mkdir -p /etc/postgresql-common/createcluster.d \
 && echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.d/icestore.conf \
 && apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 supervisor util-linux openssl tzdata curl bash ca-certificates \
 && rm -rf /var/lib/apt/lists/*
# PHP extensions Moodle needs (admin/environment.xml) and its settings.
RUN apt-get update \
 && apt-get install -y --no-install-recommends libpng-dev libjpeg62-turbo-dev libfreetype6-dev \
      libicu-dev libzip-dev libxml2-dev libpq-dev libsodium-dev \
 && docker-php-ext-configure gd --with-freetype --with-jpeg \
 && docker-php-ext-install -j"$(nproc)" gd intl zip soap exif opcache pgsql sodium \
 && apt-get purge -y --auto-remove libpng-dev libjpeg62-turbo-dev libfreetype6-dev libicu-dev libzip-dev libxml2-dev libpq-dev libsodium-dev \
 && apt-get install -y --no-install-recommends libpng16-16t64 libjpeg62-turbo libfreetype6 libicu76 libzip5 libxml2 libpq5 libsodium23 \
 && rm -rf /var/lib/apt/lists/* \
 && { echo 'max_input_vars = 5000'; echo 'memory_limit = 512M'; echo 'upload_max_filesize = 256M'; echo 'post_max_size = 256M'; \
      echo 'zend.exception_ignore_args = On'; echo 'opcache.enable = 1'; } > /usr/local/etc/php/conf.d/moodle.ini

# Moodle itself, from the release's source. Its web root is public/.
ARG MOODLE_VERSION=v5.3.2
ADD https://codeload.github.com/moodle/moodle/tar.gz/refs/tags/${MOODLE_VERSION} /tmp/moodle.tar.gz
RUN rm -rf /var/www/html && mkdir -p /var/www/html \
 && tar -xzf /tmp/moodle.tar.gz -C /var/www/html --strip-components=1 \
 && rm /tmp/moodle.tar.gz \
 && chown -R root:www-data /var/www/html \
 && sed -ri 's#DocumentRoot /var/www/html#DocumentRoot /var/www/html/public#' /etc/apache2/sites-available/000-default.conf \
 && a2enmod rewrite

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/moodle-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/moodle-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="moodle" \
      org.opencontainers.image.description="Moodle with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
