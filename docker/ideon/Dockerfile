# syntax=docker/dockerfile:1.7
#
# Ideon, as upstream ships it, plus:
#   - PostgreSQL 17 and supervisord, so the database upstream runs as a
#     second container lives in the same one;
#   - one IceStore start script that makes this install's database password
#     and SECRET_KEY on the first start and keeps them in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/3xpyth0n/ideon:1.2.2

RUN apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 supervisor openssl gosu \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/ideon-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/ideon-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ideon" \
      org.opencontainers.image.description="Ideon with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:3000/api/health || exit 1

ENTRYPOINT ["tini", "--", "/usr/local/bin/icestore-init"]
CMD []
