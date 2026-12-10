# syntax=docker/dockerfile:1.7
#
# Seafile Community Edition, as upstream ships it (seafile-mc: Seafile
# server, Seahub, nginx, cron under phusion's my_init and runit), plus:
#   - MariaDB and Redis (Ubuntu's packages) as runit services, instead of
#     the separate db and redis containers;
#   - a my_init.d step that makes this install's secrets (kept in /shared)
#     and the MariaDB data folder on first start;
#   - a start script that turns PUBLIC_URL into Seafile's hostname and
#     protocol, sets the database users, and runs upstream's enterpoint.sh.
# SeaDoc, the notification server and Caddy are left out.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM seafileltd/seafile-mc:14.0.12

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends mariadb-server redis-server openssl \
 && apt-get clean && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /etc/service/mariadb /etc/service/redis /usr/local/lib/icestore \
 && touch /etc/nginx/icestore-listen.conf /etc/nginx/icestore-guard.conf \
 && grep -q '^    listen 80;$' /etc/nginx/sites-enabled/seafile.nginx.conf \
 && sed -i 's#^    listen 80;$#    listen 80;\n    include /etc/nginx/icestore-listen.conf;\n    include /etc/nginx/icestore-guard.conf;#' \
      /etc/nginx/sites-enabled/seafile.nginx.conf

COPY mariadb.run /etc/service/mariadb/run
COPY redis.run /etc/service/redis/run
COPY icestore-prep.sh /etc/my_init.d/00_icestore.sh
COPY icestore-start.sh /usr/local/bin/icestore-start
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /etc/service/mariadb/run /etc/service/redis/run /etc/my_init.d/00_icestore.sh \
      /usr/local/bin/icestore-start /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="seafile" \
      org.opencontainers.image.description="Seafile with MariaDB and Redis inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/api2/ping/ || exit 1

# my_init runs /etc/my_init.d/00_icestore.sh (secrets, MariaDB folder),
# then runit (MariaDB, Redis, nginx, cron), then icestore-start, which ends
# in upstream's /scripts/enterpoint.sh.
ENTRYPOINT ["/sbin/my_init", "--", "/usr/local/bin/icestore-start"]
CMD []
