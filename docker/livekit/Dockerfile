# syntax=docker/dockerfile:1.7
#
# LiveKit Server, as upstream ships it (livekit/livekit-server), plus one IceStore start script
# that gives every install its own API key secret (made on first start, kept in
# /data), opens WebRTC on ports 8385 and 8386 and prints the API key and
# secret in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM livekit/livekit-server:v1.14.1

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="livekit" \
      org.opencontainers.image.description="LiveKit Server with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/livekit-server", "--bind", "0.0.0.0"]
