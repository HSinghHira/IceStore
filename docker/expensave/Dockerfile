# syntax=docker/dockerfile:1.7
#
# Expensave, as upstream ships it, plus:
#   - MariaDB from Debian and one IceStore supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that makes the database password on first
#     start and keeps it, with the database, in /data.
#
# Upstream's /boot.sh still does all of its own set-up (front-end config,
# secrets, database migrations, sign-in keys); only its last line, which
# starts upstream's supervisord, is taken out, because the IceStore one
# starts MariaDB first and then runs boot.sh, Apache and the queue worker.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM algirdasc/expensave:v1.2.0

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends mariadb-server openssl util-linux procps tzdata; \
    rm -rf /var/lib/apt/lists/* /var/lib/mysql/*; \
    grep -q '^/usr/bin/supervisord -c /etc/supervisor/supervisord.conf' /boot.sh; \
    sed -i 's#^/usr/bin/supervisord -c /etc/supervisor/supervisord.conf#true  \# IceStore runs its own supervisord#' /boot.sh

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/expensave-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/expensave-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="expensave" \
      org.opencontainers.image.description="Expensave with MariaDB inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV DATABASE_HOST=127.0.0.1 DATABASE_PORT=3306 DATABASE_USER=expensave DATABASE_NAME=expensave
EXPOSE 18000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS http://127.0.0.1:18000/ >/dev/null || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
