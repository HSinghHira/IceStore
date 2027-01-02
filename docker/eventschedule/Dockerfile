# syntax=docker/dockerfile:1.7
#
# Event Schedule, as upstream ships it (nginx, php-fpm and the scheduler
# under supervisord), plus:
#   - MariaDB (Alpine's package) as one more supervisord program, so the
#     database upstream runs as a second container lives in the same one;
#   - one IceStore start script that makes the database password on the first
#     start (kept in /data), runs upstream's entrypoint for its settings and
#     migrations, then starts everything.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/eventschedule/eventschedule:1.0.165

USER 0:0
RUN apk add --no-cache mariadb mariadb-client setpriv
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY mariadb.conf /etc/icestore-mariadb.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh \
 && cat /etc/icestore-mariadb.conf >> /etc/supervisord.conf

LABEL org.opencontainers.image.title="eventschedule" \
      org.opencontainers.image.description="Event Schedule with MariaDB inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-c", "/etc/supervisord.conf"]
