# syntax=docker/dockerfile:1.7
#
# Lyftr's web image (nginx with the web app), plus the API from upstream's
# backend image, which upstream's compose file runs as a second container.
# One IceStore start script makes JWT_SECRET on first start, keeps it and
# the SQLite database in /data, starts the API on 127.0.0.1:3000 and then
# nginx, which serves the web app and sends /api to it.
#
# The daily bumper (update-upstream.yml) moves the tags below; both images
# come from the same Lyftr release.

FROM cwlumm/lyftr-backend:v0.1.0-beta.15 AS img-api

FROM cwlumm/lyftr-frontend:v0.1.0-beta.15

RUN apk add --no-cache openssl curl tzdata
COPY --from=img-api /app/lyftr-api /usr/local/bin/lyftr-api
COPY icestore-start.sh /usr/local/bin/icestore-start
RUN chmod +x /usr/local/bin/icestore-start

LABEL org.opencontainers.image.title="lyftr" \
      org.opencontainers.image.description="Lyftr web app and API in one container with a per-install JWT secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV ENV=production PORT=3000 DB_TYPE=sqlite DB_PATH=/data/lyftr.db \
    BACKEND_ORIGIN=127.0.0.1:3000 TRUSTED_PROXIES=127.0.0.1
EXPOSE 80
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/health && curl -fsS -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["nginx", "-g", "daemon off;"]
