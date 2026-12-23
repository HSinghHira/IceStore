# syntax=docker/dockerfile:1.7
#
# SnowShare, as upstream ships it, plus:
#   - PostgreSQL 17 and supervisord, so the database upstream runs as a
#     second container lives in the same one;
#   - one IceStore start script that makes this install's database password
#     and NEXTAUTH_SECRET on the first start and keeps them in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM turodev/snowshare:2.0.0

USER root
RUN apk add --no-cache bash postgresql17 postgresql17-client postgresql17-contrib supervisor setpriv openssl curl tzdata

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/snowshare-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/snowshare-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="snowshare" \
      org.opencontainers.image.description="SnowShare with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PORT=3000 UPLOAD_DIR=/app/uploads
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:3000/api/setup/check || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
