# syntax=docker/dockerfile:1.7
#
# TimeTracker in one container: upstream's image (Flask app) plus PostgreSQL
# 16 from PGDG under supervisord, which upstream runs as a second container.
# icestore-init makes the database password and SECRET_KEY per install
# (upstream refuses to start without SECRET_KEY) and creates the database on
# the first start. Cookie and CSRF settings default to plain http, which
# upstream's NAS compose file also sets.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM drytrix/timetracker:5.25.0

USER root
# PostgreSQL's major version is pinned (16), so a newer Debian under the
# upstream image never changes the data format.
# The image already has PGDG (for its PostgreSQL 16 client), so only the
# server and supervisord are added.
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-16 supervisor openssl util-linux procps tzdata; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/timetracker-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/timetracker-svc

# Uploads and logs live in /data with the database (upstream uses three
# volumes); the image's upload folders are kept aside to fill a new one.
RUN set -eux; \
    mv /app/app/static/uploads /opt/timetracker-uploads.dist; \
    ln -s /data/uploads /app/app/static/uploads; \
    rm -rf /app/logs; ln -s /data/logs /app/logs

LABEL org.opencontainers.image.title="timetracker" \
      org.opencontainers.image.description="TimeTracker with PostgreSQL inside and a per-install secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV TZ=UTC LOG_FILE=/app/logs/timetracker.log PREFERRED_URL_SCHEME=http \
    WTF_CSRF_SSL_STRICT=false SESSION_COOKIE_SECURE=false REMEMBER_COOKIE_SECURE=false \
    CSRF_COOKIE_SECURE=false AI_ENABLED=false
EXPOSE 8080
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8080/_health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
