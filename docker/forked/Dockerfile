# syntax=docker/dockerfile:1.7
#
# Forked, as upstream ships it, plus:
#   - PostgreSQL 17 and supervisord, so the database upstream runs as a
#     second container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password (made on first start, kept in /data).
#
# Forked runs in its "editor port" mode: 8081 is the full, editable recipe
# book (no passkey needed, so it works over plain http on your network) and
# 8080 is the read-only one you can share.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/rafayelgardishyan/forked:1.1.0

USER root
RUN apk add --no-cache bash postgresql17 postgresql17-client supervisor setpriv openssl curl tzdata

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/forked-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/forked-svc

LABEL org.opencontainers.image.title="forked" \
      org.opencontainers.image.description="Forked recipe book with PostgreSQL inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PORT=8080 EDITOR_PORT=8081
EXPOSE 8080 8081
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8080/api/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
