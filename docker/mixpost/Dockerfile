# syntax=docker/dockerfile:1.7
#
# Mixpost Lite, as upstream ships it, plus:
#   - MariaDB and Redis under one more supervisord, so the database and the
#     cache upstream runs as two more containers live in the same one;
#   - one IceStore start script that makes the database password and the
#     Laravel APP_KEY for this install (kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM inovector/mixpost:v3.0.1

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata supervisor mariadb-server mariadb-client redis-server && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/mixpost-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/mixpost-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mixpost" \
      org.opencontainers.image.description="Mixpost with MariaDB inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
