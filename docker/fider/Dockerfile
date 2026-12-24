# syntax=docker/dockerfile:1.7
#
# Fider, as upstream ships it, plus:
#   - PostgreSQL 17 (PGDG, the major upstream's compose file uses) and
#     supervisord, so the database upstream runs as a second container
#     lives in the same one;
#   - Mailpit (one static binary) as the fallback mail server: Fider signs
#     people in with email links only, so until you set your own SMTP server
#     every email lands in Mailpit's web page on the second port;
#   - one IceStore start script that gives every install its own
#     JWT_SECRET and database password (made on first start, kept in /data).
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM axllent/mailpit:v1.35.1 AS img-mailpit

FROM getfider/fider:v0.42.0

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
    apt-get install -y --no-install-recommends postgresql-17 supervisor util-linux openssl tzdata; \
    apt-get purge -y gnupg; apt-get autoremove -y; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-mailpit /mailpit /usr/local/bin/mailpit
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/fider-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/fider-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="fider" \
      org.opencontainers.image.description="Fider with PostgreSQL and a fallback Mailpit inside, and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000 8025
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/_health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
