# syntax=docker/dockerfile:1.7
#
# Dragonfly, as upstream ships it, plus one IceStore start script that
# makes a per-install password on first start (kept in /data),
# hands it to the app as DFLY_requirepass and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/dragonflydb/dragonfly:v1.40.2

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="dragonfly" \
      org.opencontainers.image.description="Dragonfly with a per-install password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /data
ENTRYPOINT ["/usr/local/bin/icestore-init", "/usr/bin/tini", "--", "entrypoint.sh", "dragonfly", "--logtostderr"]
