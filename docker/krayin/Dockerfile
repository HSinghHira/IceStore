# syntax=docker/dockerfile:1.7
#
# Krayin CRM, as upstream ships it (MySQL, PHP-FPM and nginx under its own
# supervisord), plus:
#   - MySQL's data folder and Laravel's storage folder moved to /icestore,
#     seeded from the image on the first start;
#   - nginx without its IPv6 listener (it fails where IPv6 is off);
#   - one IceStore start script that makes the Laravel APP_KEY and replaces
#     upstream's default admin password with one made for this install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM webkul/krayin:2.2.0

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/*
RUN mv /var/lib/mysql /opt/krayin-seed-mysql && ln -s /icestore/mysql /var/lib/mysql \
 && mv /var/www/laravel-crm/storage /opt/krayin-seed-storage && ln -s /icestore/storage /var/www/laravel-crm/storage \
 && sed -i '/listen.*::.*80/d' /etc/nginx/conf.d/krayin.conf /etc/nginx/sites-available/default \
 && ! grep -rqE '^[[:space:]]*listen.*::' /etc/nginx/conf.d /etc/nginx/sites-available

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="krayin" \
      org.opencontainers.image.description="Krayin CRM with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
