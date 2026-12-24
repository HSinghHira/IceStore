# syntax=docker/dockerfile:1.7
#
# Ganymede, as upstream ships it (API, worker and web app under its own
# supervisord), plus:
#   - PostgreSQL 14 (PGDG, the major upstream's compose file uses) as one
#     more supervisord program, so the database upstream runs as a second
#     container lives in the same one. The API and the worker wait for it
#     (ganymede-wait-db) before they start;
#   - one IceStore start script that gives every install its own database
#     password (made on first start, kept in /data/secrets.env), makes the
#     database on the first start, then runs upstream's entrypoint.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/zibbp/ganymede:5.1.1

ENV DEBIAN_FRONTEND=noninteractive
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    install -d /usr/share/keyrings; \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg; \
    . /etc/os-release; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-14 util-linux openssl; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY wait-db.sh /usr/local/bin/ganymede-wait-db
COPY postgres.conf /opt/app/icestore-postgres.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
# Upstream's supervisord.conf: add PostgreSQL, and make the API and the
# worker wait for it. grep fails the build if upstream's lines change.
RUN set -eux; \
    chmod +x /usr/local/bin/icestore-init /usr/local/bin/ganymede-wait-db /usr/local/lib/icestore/credentials.sh; \
    conf=/opt/app/supervisord.conf; \
    grep -q '^command=gosu abc /opt/app/ganymede-api$' "$conf"; \
    grep -q "sleep 5; exec gosu abc /opt/app/ganymede-worker" "$conf"; \
    sed -i -e 's|^command=gosu abc /opt/app/ganymede-api$|command=/usr/local/bin/ganymede-wait-db gosu abc /opt/app/ganymede-api|' \
           -e 's|sleep 5; exec gosu abc /opt/app/ganymede-worker|/usr/local/bin/ganymede-wait-db; sleep 5; exec gosu abc /opt/app/ganymede-worker|' "$conf"; \
    cat /opt/app/icestore-postgres.conf >> "$conf"

LABEL org.opencontainers.image.title="ganymede" \
      org.opencontainers.image.description="Ganymede with PostgreSQL inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 4000
HEALTHCHECK --interval=60s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:4000/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/entrypoint.sh"]
