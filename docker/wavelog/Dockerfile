# syntax=docker/dockerfile:1.7
#
# Wavelog, as upstream ships it (Apache + PHP, Debian), plus MariaDB from
# Debian and supervisord, so the database upstream expects next to it lives
# in the same container. One IceStore start script makes the database and
# its password on the first start and shows them in a CREDENTIALS box for
# Wavelog's web installer.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/wavelog/wavelog:3.2.7

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends mariadb-server mariadb-client supervisor openssl; \
    rm -rf /var/lib/apt/lists/* /var/lib/mysql/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="wavelog" \
      org.opencontainers.image.description="Wavelog with MariaDB inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
