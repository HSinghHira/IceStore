# syntax=docker/dockerfile:1.7
#
# Plainpad, as upstream ships it (Apache + PHP, Debian), plus MariaDB from
# Debian and supervisord, so the MySQL database upstream expects next to it
# lives in the same container. One IceStore start script:
#   - makes the database and its password on the first start;
#   - keeps Plainpad's .env (with its APP_KEY) in /data, so sign-ins
#     survive an update;
#   - replaces the shared default admin password (12345678) with one made
#     for this install, while it is still the default, and shows it in a
#     CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM alextselegidis/plainpad:1.2.0

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends mariadb-server mariadb-client supervisor openssl curl; \
    rm -rf /var/lib/apt/lists/* /var/lib/mysql/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY set-admin.sh /usr/local/bin/icestore-set-admin
COPY set-admin.php /usr/local/lib/icestore/set-admin.php
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/icestore-set-admin /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="plainpad" \
      org.opencontainers.image.description="Plainpad with MariaDB inside and a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
