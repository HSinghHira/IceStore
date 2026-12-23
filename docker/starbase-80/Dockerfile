# syntax=docker/dockerfile:1.7
#
# Starbase 80, as upstream ships it, plus one IceStore start script. Upstream
# reads its list of links from /app/src/config/config.json, which people
# mount as a single file. ZimaOS mounts folders, so /app/src/config is the
# data folder here and the script writes a starter config.json into it on
# the first start.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM jordanroher/starbase-80:1.6.7

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="starbase-80" \
      org.opencontainers.image.description="Starbase 80 with a starter config, ready on the first start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["nginx", "-g", "daemon off;"]
