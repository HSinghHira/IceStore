# syntax=docker/dockerfile:1.7
#
# Pterodactyl Panel, as upstream ships it (nginx, php-fpm, queue worker and
# cron under supervisord), plus
#   - MariaDB and Redis from Alpine, added to upstream's supervisord, so the
#     two containers upstream's compose file adds live in the same one;
#   - one start script that makes the app key, hash salt, database password
#     and first admin on first start, runs the migrations upstream leaves to
#     you, and keeps everything in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/pterodactyl/panel:v2.0.0

USER root
RUN apk add --no-cache mariadb mariadb-client redis bash openssl tzdata

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/pterodactyl-svc
COPY supervisord-extra.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/pterodactyl-svc /usr/local/lib/icestore/credentials.sh \
 && cat /etc/icestore-supervisord.conf >> /etc/supervisord.conf

LABEL org.opencontainers.image.title="pterodactyl" \
      org.opencontainers.image.description="Pterodactyl Panel with MariaDB and Redis inside, migrated and with a first admin" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1/auth/login || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisord.conf"]
