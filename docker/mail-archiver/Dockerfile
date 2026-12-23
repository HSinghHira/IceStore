# syntax=docker/dockerfile:1.7
#
# Mail Archiver, as upstream ships it, plus:
#   - PostgreSQL 17 (PGDG) and supervisord, so the database upstream runs
#     as a second container lives in the same one;
#   - one IceStore start script that makes the database password and the
#     admin password on first start (upstream's appsettings.json ships
#     admin / secure123!), keeps them in /data and prints the login in a
#     CREDENTIALS box. Logs and the sign-in cookie keys live in /data too.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM s1t5/mailarchiver:2612.1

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
    apt-get install -y --no-install-recommends postgresql-17 supervisor openssl util-linux procps tzdata; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/mail-archiver-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/mail-archiver-svc /usr/local/lib/icestore/credentials.sh; \
    rm -rf /app/logs /app/DataProtection-Keys /app/RawMessages; \
    ln -s /data/logs /app/logs; \
    ln -s /data/keys /app/DataProtection-Keys; \
    ln -s /data/raw-messages /app/RawMessages

LABEL org.opencontainers.image.title="mail-archiver" \
      org.opencontainers.image.description="Mail Archiver with PostgreSQL inside and per-install passwords" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 5000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:5000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
