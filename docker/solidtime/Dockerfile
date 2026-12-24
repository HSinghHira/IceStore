# syntax=docker/dockerfile:1.7
#
# solidtime for IceStore: upstream's image (Laravel Octane on FrankenPHP,
# Debian) plus PostgreSQL 15 (PGDG, the major upstream's compose uses) and
# one supervisord that runs what upstream splits into four containers:
#   postgres, the web app (octane), the scheduler (supercronic) and the
#   queue worker.
# The start script (runs as root) makes APP_KEY, the Passport key pair and
# the database password on the first start (kept in /data), migrates the
# database, makes the first admin and prints the login in the CREDENTIALS
# box. Gotenberg (PDF reports) is left out; set GOTENBERG_URL to use one.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM solidtime/solidtime:0.25.0

USER root
RUN set -eux; \
    . /etc/os-release; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg openssl; \
    install -d /usr/share/postgresql-common/pgdg; \
    curl -fsSL -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc https://www.postgresql.org/media/keys/ACCC4CF8.asc; \
    echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-15; \
    rm -rf /var/lib/apt/lists/*; \
    test -x /usr/lib/postgresql/15/bin/initdb; \
    command -v setpriv; \
    mv /var/www/html/storage /opt/storage-skel; \
    ln -s /data/storage /var/www/html/storage

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="solidtime" \
      org.opencontainers.image.description="solidtime with PostgreSQL, scheduler and queue worker in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8000/health-check/up || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
