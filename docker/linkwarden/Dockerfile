# syntax=docker/dockerfile:1.7
#
# Linkwarden, as upstream ships it, plus:
#   - PostgreSQL 15 (Debian bookworm's package) and supervisord, so the
#     database upstream runs as a second container lives in the same one;
#   - one IceStore start script that gives every install its own
#     NEXTAUTH_SECRET and database password (made on first start, kept in
#     /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/linkwarden/linkwarden:v2.17.0

RUN apt-get update && \
    apt-get install -y --no-install-recommends postgresql-15 supervisor && \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/linkwarden-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/linkwarden-svc

LABEL org.opencontainers.image.title="linkwarden" \
      org.opencontainers.image.description="Linkwarden with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD /usr/bin/curl --silent --fail -o /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
