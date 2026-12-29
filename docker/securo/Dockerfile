# syntax=docker/dockerfile:1.7
#
# Securo, as upstream ships it, plus:
#   - PostgreSQL 17 (Debian's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - the web app from upstream's frontend image, served by nginx on 8080
#     with /api/ sent to the backend on 8000;
#   - one IceStore start script that runs the web app (nginx), PostgreSQL with pgvector, Redis and the Celery worker and scheduler inside, with a secret key and a database password made on the first start and kept in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

# The web app's built files come from upstream's frontend image.
FROM ghcr.io/securo-finance/securo-frontend:0.29.0 AS img-frontend

FROM ghcr.io/securo-finance/securo-backend:0.29.0

USER 0:0
RUN mkdir -p /etc/postgresql-common/createcluster.d \
 && echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.d/icestore.conf \
 && apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 postgresql-17-pgvector supervisor util-linux openssl tzdata curl bash ca-certificates nginx redis-server \
 && rm -rf /var/lib/apt/lists/*

COPY --from=img-frontend /usr/share/nginx/html /usr/share/securo-web
COPY nginx.conf /etc/nginx/securo.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/securo-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/securo-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="securo" \
      org.opencontainers.image.description="Securo with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
