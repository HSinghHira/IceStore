# syntax=docker/dockerfile:1.7
#
# TeamMapper, as upstream ships it, plus:
#   - PostgreSQL 17 and supervisord, so the database upstream runs as a
#     second container lives in the same one;
#   - one IceStore start script that makes this install's database password
#     and JWT secret on the first start and keeps them in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/b310-digital/teammapper:v0.4.4-7

USER root
RUN apk add --no-cache bash postgresql17 postgresql17-client postgresql17-contrib supervisor setpriv openssl curl tzdata

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/teammapper-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/teammapper-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="teammapper" \
      org.opencontainers.image.description="TeamMapper with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
