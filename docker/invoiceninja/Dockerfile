# syntax=docker/dockerfile:1.7
#
# Invoice Ninja, as upstream ships it (PHP-FPM, queue workers and the
# scheduler under supervisord), plus:
#   - MariaDB (Debian's package) instead of the separate mysql container;
#   - nginx on port 80 instead of the separate nginx container, with
#     upstream's own site config;
#   - one IceStore start script that makes this install's APP_KEY, database
#     password and first admin password (kept in /data), and starts MariaDB
#     before upstream's init.sh runs its migrations.
# Redis is left out: cache and sessions use files and the queue uses the
# database (Laravel's own drivers).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM invoiceninja/invoiceninja-debian:5.14.1

RUN apt-get update \
 && apt-get install -y --no-install-recommends mariadb-server nginx \
 && apt-get clean && rm -rf /var/lib/apt/lists/* \
 && rm -f /etc/nginx/sites-enabled/default \
 && cp -a /var/www/html/storage /opt/storage-skel

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord-handoff.sh /usr/local/sbin/supervisord
COPY icestore.conf /etc/supervisor/conf.d/icestore.conf
COPY nginx-site.conf /etc/nginx/conf.d/invoiceninja.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/sbin/supervisord /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="invoiceninja" \
      org.opencontainers.image.description="Invoice Ninja with MariaDB and nginx inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/health || exit 1

# icestore-init starts MariaDB, then runs upstream's init.sh (migrations,
# first account), which ends with "supervisord": /usr/local/sbin/supervisord
# (supervisord-handoff.sh) stops the temporary MariaDB and starts the real
# supervisord, which runs MariaDB, nginx, PHP-FPM, the queue workers and the
# scheduler.
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-c", "/etc/supervisor/supervisord.conf"]
