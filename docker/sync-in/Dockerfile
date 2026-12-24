# syntax=docker/dockerfile:1.7
#
# Sync-in, as upstream ships it, plus:
#   - MariaDB and supervisord, so the database upstream runs as a second
#     container lives in the same one;
#   - one IceStore start script that makes the database password, the token
#     secrets and the admin password for this install (kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM syncin/server:2.7.1

USER root
RUN apk add --no-cache bash setpriv openssl curl ca-certificates tzdata supervisor mariadb mariadb-client

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/sync-in-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/sync-in-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="sync-in" \
      org.opencontainers.image.description="Sync-in with MariaDB inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
