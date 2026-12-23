# syntax=docker/dockerfile:1.7
#
# MicroBin, as upstream ships it, plus one IceStore start script that gives
# every install its own admin password instead of the built-in m1cr0b1n.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM danielszabo99/microbin:2.1.4

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="microbin" \
      org.opencontainers.image.description="MicroBin pastebin with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["microbin"]
