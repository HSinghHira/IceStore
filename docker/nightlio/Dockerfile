# syntax=docker/dockerfile:1.7
#
# Nightlio in one container. Upstream runs two images (the Flask API and an
# nginx image with the web app); here the API image is the base, the web
# app's files are copied from the frontend image, and nginx serves them and
# passes /api/ to the API, as upstream's own nginx does.
# icestore-init makes SECRET_KEY and JWT_SECRET per install.
#
# The daily bumper (update-upstream.yml) moves both tags below.

FROM ghcr.io/shirsakm/nightlio-frontend:0.1.7 AS img-frontend

FROM ghcr.io/shirsakm/nightlio-api:0.1.7

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends nginx supervisor openssl curl; \
    rm -rf /var/lib/apt/lists/* /etc/nginx/sites-enabled/default

COPY --from=img-frontend /usr/share/nginx/html /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/nightlio.conf
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="nightlio" \
      org.opencontainers.image.description="Nightlio mood journal (API and web app) with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV RAILWAY_ENVIRONMENT=production DATABASE_PATH=/app/data/nightlio.db
EXPOSE 8080
VOLUME ["/app/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8080/api/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
