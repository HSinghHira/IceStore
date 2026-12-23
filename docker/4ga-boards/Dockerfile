# syntax=docker/dockerfile:1.7
#
# 4ga Boards, as upstream ships it, plus:
#   - PostgreSQL 17 and supervisord, so the database upstream runs as a
#     second container lives in the same one (upload rate limits use the
#     built-in memory store instead of Redis);
#   - one IceStore start script that gives every install its own SECRET_KEY,
#     database password and admin password (made on the first start, kept
#     in /data) and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/rargames/4gaboards:3.3.17

USER root
RUN apk add --no-cache bash postgresql17 postgresql17-client postgresql17-contrib supervisor setpriv openssl tzdata

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/4ga-boards-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/4ga-boards-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="4ga-boards" \
      org.opencontainers.image.description="4ga Boards with PostgreSQL inside and a per-install secret key and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:1337/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
