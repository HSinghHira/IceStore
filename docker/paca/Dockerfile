# syntax=docker/dockerfile:1.7
#
# Paca for IceStore, in one container. Upstream runs PostgreSQL, Valkey,
# RustFS (S3 storage), the Go API, the web app (Caddy), the realtime hub
# (Bun) and a Caddy gateway as separate containers. Here they all run in
# upstream's API image (Alpine) under supervisord:
#
#   - PostgreSQL 16 and Valkey from Alpine's packages (upstream's
#     postgres:16-alpine and valkey:8-alpine);
#   - RustFS, Caddy and Bun as single binaries copied from their images;
#   - the web app's built files and the realtime hub's code copied from
#     upstream's images;
#   - one Caddy gateway on port 8000 with upstream's routes.
#
# Left out: agent-runner (AI agents need the Docker socket) and the remote
# MCP server. icestore-init.sh makes every secret and the first admin
# password on the first start and keeps them in /data/secrets.env.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM pacaai/paca-web:0.24.0 AS img-web
FROM pacaai/paca-realtime:0.24.0 AS img-realtime
FROM rustfs/rustfs:1.0.7 AS img-rustfs

FROM pacaai/paca-api:0.24.0

USER root
RUN apk add --no-cache supervisor postgresql16 postgresql16-contrib postgresql16-client valkey tzdata openssl su-exec libstdc++ libgcc

COPY --from=img-web /usr/bin/caddy /usr/local/bin/caddy
COPY --from=img-web /srv /opt/paca-web
COPY --from=img-realtime /usr/local/bin/bun /usr/local/bin/bun
COPY --from=img-realtime /app /opt/realtime
COPY --from=img-rustfs /usr/bin/rustfs /usr/local/bin/rustfs

RUN set -eux; \
    rm -rf /plugins /plugins-frontend /plugins-mcp /plugins-skills; \
    ln -s /data/plugins/backend /plugins; \
    ln -s /data/plugins/frontend /plugins-frontend; \
    ln -s /data/plugins/mcp /plugins-mcp; \
    ln -s /data/plugins/skills /plugins-skills; \
    /usr/libexec/postgresql16/postgres --version; valkey-server --version; caddy version; bun --version; rustfs --version || true

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-svc.sh /usr/local/bin/icestore-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY Caddyfile /etc/icestore/Caddyfile
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/icestore-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="paca" \
      org.opencontainers.image.description="Paca with PostgreSQL, Valkey, RustFS, web, realtime and gateway inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8000/api/healthz || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
