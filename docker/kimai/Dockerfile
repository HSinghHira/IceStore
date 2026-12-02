# syntax=docker/dockerfile:1.7
#
# Kimai, as upstream ships it, plus:
#   - MariaDB and supervisord, so the database upstream runs as a second
#     container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password and secrets (made on first start, kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM kimai/kimai2:2.74.0

RUN apt-get update && \
    apt-get install -y --no-install-recommends mariadb-server supervisor openssl curl && \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/kimai-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/kimai-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="kimai" \
      org.opencontainers.image.description="Kimai with MariaDB inside and a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8001
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8001/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
