# syntax=docker/dockerfile:1.7
#
# AdventureLog, as upstream ships it (its own all-in-one image: SvelteKit
# frontend, Django backend, worker, memcached and nginx), plus:
#   - PostgreSQL 16 with PostGIS 3 from PGDG (the major upstream's
#     postgis/postgis:16-3.5 uses), so the database upstream runs as a second
#     container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password and admin password (made on first start, kept in /data) and
#     prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/seanmorley15/adventurelog:v0.14.0

USER root
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg openssl; \
    . /etc/os-release; \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-16 postgresql-16-postgis-3; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY handoff.sh /usr/local/bin/adventurelog-handoff
COPY postgres.conf /tmp/icestore-postgres.conf
# Upstream's supervisord programs plus PostgreSQL.
RUN cat /aio/supervisord.conf /tmp/icestore-postgres.conf > /etc/icestore-supervisord.conf && rm /tmp/icestore-postgres.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/adventurelog-handoff /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="adventurelog" \
      org.opencontainers.image.description="AdventureLog with PostgreSQL and PostGIS inside and a per-install database and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=900s --retries=5 \
  CMD python3 -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:80/health')" || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
