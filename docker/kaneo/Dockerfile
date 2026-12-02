# syntax=docker/dockerfile:1.7
#
# Kaneo, as upstream ships it, plus:
#   - PostgreSQL 17 and supervisord, so the database upstream runs as a second
#     container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password and secrets (made on first start, kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/usekaneo/kaneo:2.50.0

USER root
RUN apk add --no-cache bash postgresql17 postgresql17-client supervisor setpriv openssl curl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/kaneo-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/kaneo-svc

LABEL org.opencontainers.image.title="kaneo" \
      org.opencontainers.image.description="Kaneo with PostgreSQL inside and a per-install auth secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 5173
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:5173/api/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
