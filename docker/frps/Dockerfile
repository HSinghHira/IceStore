# syntax=docker/dockerfile:1.7
#
# frp Server, as upstream ships it (snowdreamtech/frps), plus one IceStore start script
# that writes a frps.toml with its own dashboard password and client token on
# the first start (kept in /data) and prints them in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM snowdreamtech/frps:0.69.1

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="frps" \
      org.opencontainers.image.description="frp Server with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["frps", "-c", "/data/frps.toml"]
