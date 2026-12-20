# syntax=docker/dockerfile:1.7
#
# Pangolin all-in-one. CI runs ../_common/capture-meta.sh first (it fills ./meta).
# The daily bumper (update-upstream.yml) keeps the FROM lines current.
#
# Services inside (upstream's install/config/docker-compose.yml, SQLite edition):
#   pangolin   chroot   (Node: API on 3000, internal API on 3001, dashboard on 3002,
#                        integration API on 3003, AI gateway on 3005; SQLite in /app/config)
#   gerbil     chroot   (WireGuard edge for Newt sites and clients, HTTP on 3004,
#                        WireGuard on 7327/udp and 7328/udp, SNI proxy on 8443)
#   traefik    chroot   (the public reverse proxy on 80 and 443 with Let's Encrypt and
#                        the Badger auth plugin; routes come from Pangolin over HTTP)
#   gateway    built-in (nginx on 8080: a local page that sends people to the dashboard)

FROM fosrl/pangolin:1.28.3 AS img-pangolin
FROM fosrl/gerbil:1.6.1 AS img-gerbil
# auto-update: keep-minor (the Traefik line Pangolin's installer ships with)
FROM traefik:v3.7.23 AS img-traefik

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates curl nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*

# Chroot services: the whole upstream filesystem, one folder each.
COPY --from=img-pangolin / /opt/rootfs/pangolin/
COPY --from=img-gerbil / /opt/rootfs/gerbil/
COPY --from=img-traefik / /opt/rootfs/traefik/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="pangolin" \
      org.opencontainers.image.description="Pangolin tunneled reverse proxy (Pangolin, Gerbil, Traefik) in a single container" \
      org.opencontainers.image.licenses="AGPL-3.0" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080 80 443 7327/udp 7328/udp
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/healthz || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
