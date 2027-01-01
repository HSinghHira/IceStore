# syntax=docker/dockerfile:1.7
#
# MicroBin, as upstream ships it, plus one IceStore start script that gives
# every install its own admin password instead of the built-in m1cr0b1n.
#
# The daily bumper (update-upstream.yml) moves the tag below.

# Upstream's image is distroless since 2.2 (no /bin/sh for the start script),
# so its binary goes onto Debian trixie, the same release it is built on.
FROM danielszabo99/microbin:2.2.0 AS img-microbin

FROM debian:trixie-slim
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates tzdata libssl3t64 libgomp1 curl && \
    rm -rf /var/lib/apt/lists/*
COPY --from=img-microbin /usr/bin/microbin /usr/bin/microbin
COPY --from=img-microbin --chown=65532:65532 /app/microbin_data /app/microbin_data
WORKDIR /app

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="microbin" \
      org.opencontainers.image.description="MicroBin pastebin with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["microbin"]
