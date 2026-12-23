# syntax=docker/dockerfile:1.7
#
# wanderer, as upstream ships it (the web image), plus:
#   - PocketBase from upstream's wanderer-db image and Meilisearch, which
#     upstream's compose file runs as two more containers, started by
#     supervisord in this one;
#   - one IceStore start script that makes the Meilisearch master key, the
#     PocketBase encryption key and the proxy secret on first start and
#     keeps them, with all data, in /data.
#
# The daily bumper (update-upstream.yml) moves the tags below; the db image
# must stay on the same version as the web image.

FROM flomp/wanderer-db:v0.21.2 AS img-db
# auto-update: keep-minor
FROM getmeili/meilisearch:v1.36.0 AS img-search

FROM flomp/wanderer-web:v0.21.2

RUN apk add --no-cache supervisor setpriv openssl tzdata bash sed curl libgcc
COPY --from=img-db /pocketbase /opt/wanderer-db/pocketbase
COPY --from=img-db /migrations /opt/wanderer-db/migrations
COPY --from=img-db /templates /opt/wanderer-db/templates
COPY --from=img-search /bin/meilisearch /usr/local/bin/meilisearch

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/wanderer-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/wanderer-svc; \
    rm -rf /app/uploads; ln -s /data/uploads /app/uploads

LABEL org.opencontainers.image.title="wanderer" \
      org.opencontainers.image.description="wanderer with PocketBase and Meilisearch inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV NODE_ENV=production PORT=3000 MEILI_URL=http://127.0.0.1:7700 \
    PUBLIC_POCKETBASE_URL=http://127.0.0.1:8090 UPLOAD_FOLDER=/data/uploads \
    MEILI_NO_ANALYTICS=true
EXPOSE 3000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
