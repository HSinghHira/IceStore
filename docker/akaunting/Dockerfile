# syntax=docker/dockerfile:1.7
#
# Akaunting, as upstream ships it, plus:
#   - MariaDB and supervisord, so the database upstream runs as a second
#     container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password and secrets (made on first start, kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM akaunting/akaunting:3.3.2

RUN apt-get update && \
    apt-get install -y --no-install-recommends mariadb-server supervisor openssl curl && \
    rm -rf /var/lib/apt/lists/*

# The start script keeps .env in /icestore; this is the first copy.
RUN cp /var/www/html/.env /var/www/html/.env.icestore-default

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/akaunting-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/akaunting-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="akaunting" \
      org.opencontainers.image.description="Akaunting with MariaDB inside, installed on first start with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:80/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
