# syntax=docker/dockerfile:1.7
#
# Rocket.Chat all-in-one. CI runs ../_common/capture-meta.sh first (it fills ./meta).
# The daily bumper (update-upstream.yml) moves the tags below.
#
# Services inside:
#   mongo       chroot   (the official mongo image as-is, run as a one-node
#                         replica set "rs0" on 127.0.0.1; Rocket.Chat needs a
#                         replica set for its change streams)
#   rocketchat  chroot   (the official rocket.chat image as-is, on 3000)
#   gateway     built-in (nginx on 8080)
#
# Two chroots because the Rocket.Chat image is Alpine (musl) and MongoDB only
# ships glibc builds. Left out from upstream's rocketchat-compose: Traefik
# (TLS), NATS and the Prometheus/Grafana monitoring stack.

FROM rocketchat/rocket.chat:9.0.0 AS img-rocketchat
# auto-update: keep-minor (Rocket.Chat 9.0 is tested with MongoDB 8.2)
FROM mongo:8.2.12 AS img-mongo

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates curl nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*

# Chroot services: the whole upstream filesystems.
COPY --from=img-rocketchat / /opt/rootfs/rocketchat/
COPY --from=img-mongo      / /opt/rootfs/mongo/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="rocketchat" \
      org.opencontainers.image.description="Rocket.Chat with MongoDB in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/info || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
