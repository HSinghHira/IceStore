# syntax=docker/dockerfile:1.7
#
# Kalende, as upstream ships it, plus:
#   - PostgreSQL 18 and supervisord, so the database upstream runs as a
#     second container lives in the same one;
#   - one IceStore start script that makes this install's database password,
#     setup code and secret on the first start and keeps them in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/cunae-dev/kalende:1.1.0

USER 0:0
RUN apk add --no-cache bash postgresql18 postgresql18-client postgresql18-contrib supervisor setpriv openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/kalende-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/kalende-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="kalende" \
      org.opencontainers.image.description="Kalende with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=60s --timeout=10s --start-period=120s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:3000/api/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
