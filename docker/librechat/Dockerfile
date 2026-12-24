# syntax=docker/dockerfile:1.7
#
# LibreChat for IceStore, in one container: upstream's LibreChat image with
# MongoDB and Meilisearch inside (upstream runs them as three containers).
#
#   - Meilisearch (conversation search) is one static binary, copied from its
#     image and run directly.
#   - MongoDB needs glibc, so its whole image sits in /opt/rootfs/mongo and
#     runs there with chroot (the container is privileged so /proc and /dev
#     can be mounted for it). Its data is /data/mongo.
#   - supervisord starts all three; icestore-init.sh makes the secrets
#     (CREDS_KEY, CREDS_IV, JWT secrets, Meilisearch key) on the first start
#     and keeps them in /data/secrets.env.
#
# The RAG API (file chat with embeddings) and the admin panel are left out.
#
# The daily bumper (update-upstream.yml) moves the tags below.

# auto-update: keep-minor (upstream's compose uses mongo:8.0)
FROM mongo:8.0.40 AS img-mongo
FROM getmeili/meilisearch:v1.60.2 AS img-meili

FROM ghcr.io/danny-avila/librechat:v0.8.7

USER root
RUN apk add --no-cache supervisor tzdata openssl su-exec
COPY --from=img-meili /bin/meilisearch /usr/local/bin/meilisearch
COPY --from=img-mongo / /opt/rootfs/mongo/
RUN set -eux; \
    for d in uploads client/public/images api/logs skill; do \
      rm -rf "/app/$d"; \
    done; \
    ln -s /data/uploads /app/uploads; \
    ln -s /data/images /app/client/public/images; \
    ln -s /data/logs /app/api/logs; \
    ln -s /data/skill /app/skill

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-svc.sh /usr/local/bin/icestore-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/icestore-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="librechat" \
      org.opencontainers.image.description="LibreChat with MongoDB and Meilisearch inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
EXPOSE 3080
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:3080/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
