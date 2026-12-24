# syntax=docker/dockerfile:1.7
#
# Monica, as upstream ships it, plus:
#   - MariaDB and supervisord, so the database upstream runs as a second
#     container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password and secrets (made on first start, kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM monica:6.0.0-apache

# Upstream's image runs as www-data; apt, MariaDB and supervisord need root.
# Apache still drops to www-data on its own.
USER root
RUN apt-get update && \
    apt-get install -y --no-install-recommends mariadb-server supervisor openssl curl && \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/monica-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/monica-svc

LABEL org.opencontainers.image.title="monica" \
      org.opencontainers.image.description="Monica with MariaDB inside and a per-install APP_KEY" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:80/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
