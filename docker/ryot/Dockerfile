# syntax=docker/dockerfile:1.7
#
# Ryot, as upstream ships it, plus:
#   - PostgreSQL 15 (from PGDG; Ryot needs 15 or newer) and
#     supervisord, so the database upstream runs as a second container lives
#     in the same one;
#   - one IceStore start script that gives every install its own
#     SERVER_ADMIN_ACCESS_TOKEN (made on first start, kept in /data).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/ignisda/ryot:v11.1.0

USER root
# Upstream moved to Debian trixie, which has no postgresql-15, so it comes from
# the PostgreSQL apt repository (PGDG); existing installs keep their 15 data.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    install -d /usr/share/keyrings; \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg; \
    . /etc/os-release; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-15 supervisor openssl; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/ryot-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/ryot-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ryot" \
      org.opencontainers.image.description="Ryot with PostgreSQL inside and a per-install admin access token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8000
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8000/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
