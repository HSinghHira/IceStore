# syntax=docker/dockerfile:1.7
#
# Your Spotify, as linuxserver.io ships it, with MongoDB inside the
# container, so it is one app with one folder:
#   - MongoDB 8.0 is the whole official image under /opt/rootfs/mongo, run
#     with its own loader and libraries by mongo-run.sh (no chroot, no
#     privileges) as the s6 service svc-mongo on 127.0.0.1:27017. Your
#     Spotify needs MongoDB 5 or newer, which on x86 needs a CPU with AVX.
#   - init-icestore-mongo waits for it before Your Spotify starts.
#   - the start script checks APP_URL and sets the database address.
#
# The daily bumper (update-upstream.yml) moves the tags below.

# auto-update: keep-minor
FROM mongo:8.0.40 AS img-mongo

FROM lscr.io/linuxserver/your_spotify:1.20.0-ls179

COPY --from=img-mongo / /opt/rootfs/mongo/
COPY --chmod=755 mongo-run.sh /usr/local/bin/mongo-run

COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN set -eux; \
    apk add --no-cache openssl; \
    for s in svc-mongo init-icestore-mongo; do \
      chmod +x "/etc/s6-overlay/s6-rc.d/$s/run"; \
      touch "/etc/s6-overlay/s6-rc.d/user/contents.d/$s"; \
    done; \
    touch /etc/s6-overlay/s6-rc.d/svc-your_spotify/dependencies.d/init-icestore-mongo; \
    /usr/local/bin/mongo-run mongod --version

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="your-spotify" \
      org.opencontainers.image.description="Your Spotify with MongoDB inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
