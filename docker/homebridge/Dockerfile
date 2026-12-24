# syntax=docker/dockerfile:1.7
#
# Homebridge, as upstream ships it, plus one IceStore start script. The app
# runs on the host network, so its web page can't be remapped; on the first
# start (no config.json yet) the script writes upstream's default config
# with the web page on 7776 instead of 8581, then runs upstream's /init.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM homebridge/homebridge:2026-12-22

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="homebridge" \
      org.opencontainers.image.description="Homebridge with its web page on port 7776" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
