# syntax=docker/dockerfile:1.7
#
# SuiteCRM 8 in one container: upstream publishes no image, so this is the
# official release zip on PHP with Apache (the extensions SuiteCRM's
# install guide lists), plus MariaDB and supervisord, which also runs
# SuiteCRM's scheduler every minute. The whole CRM lives in /data/html,
# because SuiteCRM keeps uploads, custom modules and its config inside its
# own folder. The start script installs it on first start with upstream's
# suitecrm:app:install command and an admin password made for this
# install, and writes PUBLIC_URL into the config on every start.
#
# The PHP tag below is moved by the daily bumper; SUITECRM_VERSION is the
# GitHub release, bumped by hand together with docker/suitecrm/VERSION.

# auto-update: keep-minor
FROM php:8.3.38-apache-trixie

ARG SUITECRM_VERSION=8.10.4

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libzip-dev libpng-dev libjpeg62-turbo-dev libfreetype-dev libicu-dev libxml2-dev libldap2-dev \
      mariadb-server supervisor openssl tzdata unzip \
 && docker-php-ext-configure gd --with-jpeg --with-freetype \
 && docker-php-ext-install -j"$(nproc)" mysqli pdo_mysql gd intl zip soap ldap bcmath opcache \
 && rm -rf /var/lib/apt/lists/* \
 && a2enmod rewrite headers \
 && printf 'upload_max_filesize=64M\npost_max_size=64M\nmemory_limit=512M\nmax_execution_time=300\ndisplay_errors=Off\nlog_errors=On\n' > /usr/local/etc/php/conf.d/suitecrm.ini \
 && printf '<Directory /var/www/html/public/>\n    Options FollowSymLinks\n    AllowOverride All\n    Require all granted\n</Directory>\n' > /etc/apache2/conf-enabled/suitecrm.conf \
 && sed -i 's#DocumentRoot /var/www/html$#DocumentRoot /var/www/html/public#' /etc/apache2/sites-available/000-default.conf \
 && sed -i 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf \
 && sed -i 's/<VirtualHost \*:80>/<VirtualHost *:8080>/' /etc/apache2/sites-available/000-default.conf

ADD https://github.com/SuiteCRM/SuiteCRM-Core/releases/download/v${SUITECRM_VERSION}/SuiteCRM-${SUITECRM_VERSION}.zip /tmp/suitecrm.zip
RUN mkdir -p /opt/suitecrm \
 && unzip -q /tmp/suitecrm.zip -d /opt/suitecrm \
 && rm -f /tmp/suitecrm.zip \
 && test -f /opt/suitecrm/bin/console \
 && chown -R www-data:www-data /opt/suitecrm

WORKDIR /

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/suitecrm-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/suitecrm-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="suitecrm" \
      org.opencontainers.image.description="SuiteCRM 8 release with MariaDB in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
