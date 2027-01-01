# syntax=docker/dockerfile:1.7
#
# InvoicePlane for IceStore, in one container. Upstream publishes no image;
# its compose.yml builds resources/docker/Containerfile (composer and yarn
# build stages, php 8.2 apache, entrypoint.sh that writes ipconfig.php, runs
# migrations and makes the first admin) next to a MariaDB container. This is
# that Containerfile on the release tarball, plus MariaDB from Debian's apt and
# supervisord. icestore-init.sh makes the database, its password, the
# encryption key and the admin password per install, then supervisord starts
# MariaDB and upstream's entrypoint.sh with Apache.
#
# One change to upstream: base_url follows the address in the browser unless
# PUBLIC_URL is set (application/config/config.php reads IP_URL; "auto" here
# means "use the browser's address").
#
# To update InvoicePlane, change IP_VERSION below and x-casaos.version in the
# compose file, and raise docker/invoiceplane/VERSION.

ARG IP_VERSION=v1.7.2

FROM composer:2.11.4 AS img-composer

FROM img-composer AS src
ARG IP_VERSION
ADD https://github.com/InvoicePlane/InvoicePlane/archive/refs/tags/${IP_VERSION}.tar.gz /tmp/ip.tar.gz
WORKDIR /src
RUN tar -xzf /tmp/ip.tar.gz --strip-components=1 \
 && composer install --no-dev --no-interaction --optimize-autoloader --no-progress --ignore-platform-reqs

FROM node:26.15.1-slim AS img-node

FROM img-node AS assets
WORKDIR /app
COPY --from=src /src/package.json /src/yarn.lock /src/Gruntfile.js ./
COPY --from=src /src/assets ./assets
# Node 25 and later ship no yarn, so install classic yarn first.
RUN npm install -g --no-audit --no-fund yarn@1 && yarn install --frozen-lockfile && yarn build

# Upstream's Containerfile builds on PHP 8.2, so keep that line.
# auto-update: keep-minor
FROM php:8.2.37-apache-trixie

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        libfreetype6-dev libjpeg62-turbo-dev libpng-dev libxml2-dev libonig-dev libzip-dev \
        mariadb-server mariadb-client supervisor openssl curl util-linux; \
    docker-php-ext-configure gd --with-freetype --with-jpeg; \
    docker-php-ext-install -j"$(nproc)" bcmath gd mbstring mysqli xml zip; \
    a2enmod rewrite; \
    rm -rf /var/lib/apt/lists/*; \
    sed -i '/<Directory \/var\/www\/>/,/<\/Directory>/ s/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf

COPY --from=src /src/vendor /var/www/html/vendor
COPY --from=assets /app/assets /var/www/html/assets
COPY --from=src /src/application /var/www/html/application
COPY --from=src /src/storage /var/www/html/storage
COPY --from=src /src/uploads /var/www/html/uploads
COPY --from=src /src/favicon.ico /src/index.php /src/robots.txt /var/www/html/
COPY --from=src /src/htaccess /var/www/html/.htaccess
COPY --from=src /src/resources/docker/entrypoint.sh /usr/local/bin/entrypoint.sh

RUN set -eux; \
    f=/var/www/html/application/config/config.php; \
    grep -q "^\$config\['base_url'\] = env('IP_URL');" "$f"; \
    sed -i "s|^\$config\['base_url'\] = env('IP_URL');|\$config['base_url'] = (env('IP_URL') \&\& env('IP_URL') !== 'auto') ? env('IP_URL') : (((!empty(\$_SERVER['HTTPS']) \&\& \$_SERVER['HTTPS'] !== 'off') \|\| (\$_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https' ? 'https' : 'http') . '://' . (\$_SERVER['HTTP_HOST'] ?? 'localhost') . '/');|" "$f"; \
    grep -q "HTTP_HOST" "$f"; \
    chmod +x /usr/local/bin/entrypoint.sh; \
    for d in uploads storage; do mkdir -p "/opt/invoiceplane/$d"; cp -a "/var/www/html/$d/." "/opt/invoiceplane/$d/"; done; \
    chown -R www-data:www-data /var/www/html; \
    find /var/www/html -type d -exec chmod 755 {} \; ; \
    find /var/www/html -type f -exec chmod 644 {} \;

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/supervisor/invoiceplane.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="invoiceplane" \
      org.opencontainers.image.description="InvoicePlane invoicing with MariaDB in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /var/www/html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1/sessions/login || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
