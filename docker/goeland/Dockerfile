# syntax=docker/dockerfile:1.7
#
# Goeland for IceStore: upstream's image plus a small status page.
#
# Goeland has no web interface: it reads config.toml and sends feeds as
# email digests (or writes them as HTML files) on a schedule. ZimaOS needs a
# page to open, so BusyBox httpd serves one on port 8080: the digests that
# were written as HTML files, where the config file is and the end of the
# log. The start script writes a starter config.toml on the first start,
# runs `goeland daemon` (restarted if it stops, so a typo in the config
# never takes the page down) and keeps everything in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/slurdge/goeland:v0.31.0

USER root
RUN apk add --no-cache busybox-extras su-exec tzdata
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY status.sh /usr/local/bin/goeland-status
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/goeland-status

LABEL org.opencontainers.image.title="goeland" \
      org.opencontainers.image.description="goeland daemon with a starter config and a status page on port 8080" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /data
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
