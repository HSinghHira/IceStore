# syntax=docker/dockerfile:1.7
#
# The UniFi Network Application, as linuxserver.io ships it, with MongoDB
# inside the container, so it is one app with one folder:
#   - MongoDB 4.4 is the whole official image under /opt/rootfs/mongo, run
#     with its own loader and libraries by mongo-run.sh (no chroot, no
#     privileges) as the s6 service svc-mongo on 127.0.0.1:27017. 4.4 is the
#     newest MongoDB that runs without AVX, which many small home servers
#     lack; UniFi supports 3.6 to 8.0.
#   - init-icestore-mongo makes the unifi database user with this install's
#     password before UniFi's own init (which only waits 30 seconds).
#   - init-icestore-ports makes UniFi listen on the same ports ZimaOS
#     publishes (8538 web, 8539 inform, 8540 STUN), since it tells devices
#     its own port numbers.
#
# The daily bumper (update-upstream.yml) moves the tags below.

# auto-update: keep-minor
FROM mongo:4.4.30 AS img-mongo

FROM lscr.io/linuxserver/unifi-network-application:10.6.111-ls161

COPY --from=img-mongo / /opt/rootfs/mongo/
COPY --chmod=755 mongo-run.sh /usr/local/bin/mongo-run

COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN set -eux; \
    for s in svc-mongo init-icestore-mongo init-icestore-ports; do \
      chmod +x "/etc/s6-overlay/s6-rc.d/$s/run"; \
      touch "/etc/s6-overlay/s6-rc.d/user/contents.d/$s"; \
    done; \
    touch /etc/s6-overlay/s6-rc.d/init-unifi-network-application-config/dependencies.d/init-icestore-mongo \
          /etc/s6-overlay/s6-rc.d/init-config-end/dependencies.d/init-icestore-ports; \
    command -v openssl >/dev/null || (apt-get update && apt-get install -y --no-install-recommends openssl && rm -rf /var/lib/apt/lists/*); \
    /usr/local/bin/mongo-run mongod --version

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="unifi-network-application" \
      org.opencontainers.image.description="UniFi Network Application with MongoDB 4.4 inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
