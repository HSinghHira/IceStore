# syntax=docker/dockerfile:1.7
#
# HeyForm in one container. Upstream runs HeyForm, MongoDB and KeyDB
# (Redis) as separate containers. Here MongoDB runs from upstream's mongo
# image files on 127.0.0.1, Redis comes from apt, and HeyForm runs from
# its own image. aio-init.sh makes the session and form encryption keys
# on the first start. Email verification is off unless
# VERIFY_USER_EMAIL is set, since it needs a mail server.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM mongo:7.0.50 AS img-mongo
FROM heyform/community-edition:v3.0.8 AS img-heyform

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates redis-server; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-mongo / /opt/rootfs/mongo/
COPY --from=img-heyform / /opt/rootfs/heyform/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="heyform" \
      org.opencontainers.image.description="HeyForm in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
