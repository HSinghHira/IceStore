# syntax=docker/dockerfile:1.7
#
# Seatsurfing, as upstream ships it, in one container with the PostgreSQL that
# upstream runs as a second container:
#   - the official postgres image (Debian) is the base, so PostgreSQL, initdb
#     and its tools are the ones upstream's compose file uses;
#   - the Seatsurfing server and its web UI are copied in from upstream's
#     image (distroless, so it has no shell to start a database in);
#   - one IceStore start script makes the database password, the 32-character
#     CRYPT_KEY, the JWT key pair and the first admin password on first start,
#     keeps them in /data and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves both tags below.

FROM seatsurfing/backend:1.151.0 AS img-seatsurfing

# auto-update: keep-major (a new PostgreSQL major needs a dump and restore)
FROM postgres:18.7-trixie

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends supervisor openssl ca-certificates curl tzdata; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-seatsurfing /app /app

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/seatsurfing-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/seatsurfing-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="seatsurfing" \
      org.opencontainers.image.description="Seatsurfing with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PUBLIC_LISTEN_ADDR=0.0.0.0:8080 STATIC_UI_PATH=/app/ui FILESYSTEM_BASE_PATH=/app
WORKDIR /app
EXPOSE 8080
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD curl -fsS http://127.0.0.1:8080/ui/ >/dev/null || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
