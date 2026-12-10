# syntax=docker/dockerfile:1.7
#
# MediaCMS, as upstream ships it (web, nginx, Celery workers and beat under
# its own supervisord), plus:
#   - PostgreSQL 17 (PGDG, the major upstream's compose file uses) and Redis,
#     so the database and queue upstream runs as two more containers live in
#     the same one;
#   - more settings read from env vars (sign-up, who may upload, email, ...)
#     added to upstream's docker local_settings.py;
#   - one IceStore start script that gives every install its own SECRET_KEY
#     (7.2.0 ships a fixed one), database password and admin password (made
#     on first start, kept in /data) and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below. Upstream's
# image is amd64 only.

FROM mediacms/mediacms:7.2.0

# PostgreSQL's major version is pinned (17), so a newer Debian under the
# upstream image never changes the data format.
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    . /etc/os-release; \
    install -d /usr/share/keyrings; \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-17 redis-server openssl util-linux; \
    rm -f /usr/sbin/policy-rc.d; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY handoff.sh /usr/local/bin/icestore-handoff
COPY svc.sh /usr/local/bin/mediacms-svc
# PostgreSQL and Redis under upstream's supervisord (it reads conf.d/*.conf).
COPY supervisord-icestore.conf /etc/supervisor/conf.d/supervisord-icestore.conf
COPY local_settings_extra.py /tmp/local_settings_extra.py
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN set -eux; \
    chmod +x /usr/local/bin/icestore-init /usr/local/bin/icestore-handoff /usr/local/bin/mediacms-svc /usr/local/lib/icestore/credentials.sh; \
    f=/home/mediacms.io/mediacms/deploy/docker/local_settings.py; \
    grep -q "^DATABASES" "$f"; \
    cat /tmp/local_settings_extra.py >> "$f"; rm /tmp/local_settings_extra.py

LABEL org.opencontainers.image.title="mediacms" \
      org.opencontainers.image.description="MediaCMS with PostgreSQL and Redis inside and a per-install secret key and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
