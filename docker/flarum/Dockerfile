# syntax=docker/dockerfile:1.7
#
# Flarum (crazymax/flarum, s6-overlay, nginx and PHP-FPM), plus:
#   - MariaDB as one more s6 service, so the database upstream runs as a
#     second container lives in the same one;
#   - one IceStore start script that makes the database and its password for
#     this install (kept in /icestore) and points Flarum at it.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM crazymax/flarum:2.0.2

USER root
RUN apk add --no-cache bash setpriv openssl curl ca-certificates tzdata mariadb mariadb-client
COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN chmod +x /etc/s6-overlay/s6-rc.d/icestore-mariadb/run && mkdir -p /etc/s6-overlay/s6-rc.d/user/contents.d && touch /etc/s6-overlay/s6-rc.d/user/contents.d/icestore-mariadb

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="flarum" \
      org.opencontainers.image.description="Flarum with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
