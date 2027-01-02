# syntax=docker/dockerfile:1.7
#
# rsnapshot, as linuxserver.io ships it, plus a small IceStore status page on port
# 8080: whether it runs, what to set up, and the end of its log. rsnapshot has no
# web page of its own, and ZimaOS needs one to open. The image also skips its own snapshots folder when backing up /DATA.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/rsnapshot:1.5.1-r0-ls173

RUN apk add --no-cache busybox-extras
COPY --chmod=755 root/ /
COPY --chmod=755 icestore-exclude.sh /custom-cont-init.d/90-icestore-exclude
ENV ICESTORE_STATUS_PORT=8080

LABEL org.opencontainers.image.title="rsnapshot" \
      org.opencontainers.image.description="rsnapshot with an IceStore status page" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream's own entrypoint, unchanged.
ENTRYPOINT ["/init"]
