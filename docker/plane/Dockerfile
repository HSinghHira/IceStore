# syntax=docker/dockerfile:1.7
#
# Plane for IceStore, in one container. Upstream's community all-in-one
# image already runs the API, worker, beat, live server, web apps and Caddy
# under supervisord, but needs PostgreSQL, Redis, RabbitMQ and S3 storage
# from outside. Here they run inside too:
#
#   - PostgreSQL 17 and Valkey from Alpine's packages;
#   - RustFS (S3 storage) as a single binary from its image, reached by the
#     browser through Caddy at /uploads/, like upstream's MinIO setup;
#   - Celery uses Valkey as its broker instead of RabbitMQ.
#
# icestore-init.sh makes every secret on the first start and keeps them in
# /data/secrets.env. The daily bumper (update-upstream.yml) moves the tags.

FROM rustfs/rustfs:1.1.0 AS img-rustfs

FROM makeplane/plane-aio-community:v1.5.3

USER root
RUN apk add --no-cache postgresql17 postgresql17-contrib postgresql17-client valkey tzdata openssl su-exec libstdc++ libgcc

COPY --from=img-rustfs /usr/bin/rustfs /usr/local/bin/rustfs

# Send uploads to RustFS (bucket "uploads"), the way upstream's proxy sends
# them to MinIO. Plane signs upload links with the address the browser used.
RUN set -eux; \
    grep -q 'handle /live/\*' /app/proxy/Caddyfile; \
    sed -i 's#^\(\s*\)handle /live/\* {#\1handle /uploads* {\n\1    reverse_proxy 127.0.0.1:9000\n\1}\n\n\1handle /live/* {#' /app/proxy/Caddyfile; \
    grep -q 'reverse_proxy 127.0.0.1:9000' /app/proxy/Caddyfile; \
    caddy validate --config /app/proxy/Caddyfile --adapter caddyfile 2>/dev/null || true; \
    /usr/libexec/postgresql17/postgres --version; valkey-server --version; rustfs --version || true

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-svc.sh /usr/local/bin/icestore-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/icestore-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="plane" \
      org.opencontainers.image.description="Plane Community with PostgreSQL, Valkey and RustFS inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/api/instances/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
