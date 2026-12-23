# syntax=docker/dockerfile:1.7
#
# GlitchTip, as upstream ships it, plus PostgreSQL 17 and supervisord, so the
# database upstream runs as a second container lives in the same one, and
# one IceStore start script that makes this install's SECRET_KEY, database
# password and admin password on the first start. GlitchTip 7 runs without
# Valkey/Redis: the cache and task queue use PostgreSQL.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM glitchtip/glitchtip:7.0.3

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 supervisor curl \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/glitchtip-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/glitchtip-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="glitchtip" \
      org.opencontainers.image.description="GlitchTip error tracking with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8000/api/0/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
