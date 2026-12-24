# syntax=docker/dockerfile:1.7
#
# Admidio, as upstream ships it (Apache + PHP on Ubuntu), plus MariaDB from
# Ubuntu and supervisord, so the database Admidio needs lives in the same
# container. One IceStore start script makes the database and its password
# on the first start (kept in /data) and hands them to upstream's
# startup.sh, which writes config.php. The first admin is made in
# Admidio's own web installer.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM admidio/admidio:5.0.20

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends mariadb-server mariadb-client supervisor openssl; \
    rm -rf /var/lib/apt/lists/* /var/lib/mysql/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="admidio" \
      org.opencontainers.image.description="Admidio with MariaDB inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8080/system/health.php || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
