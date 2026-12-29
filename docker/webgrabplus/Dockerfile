# syntax=docker/dockerfile:1.7
#
# WebGrab+Plus, as linuxserver.io ships it, plus a small IceStore status page on port
# 8080: whether it runs, what to set up, and the end of its log. WebGrab+Plus has no
# web page of its own, and ZimaOS needs one to open. The image also serves guide.xml on the same port.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/webgrabplus:5.6.1-ls312

RUN apk add --no-cache busybox-extras
COPY --chmod=755 root/ /
RUN ln -s /data/guide.xml /usr/local/share/icestore-status/guide.xml
ENV ICESTORE_STATUS_PORT=8080

LABEL org.opencontainers.image.title="webgrabplus" \
      org.opencontainers.image.description="WebGrab+Plus with an IceStore status page" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream's own entrypoint, unchanged.
ENTRYPOINT ["/init"]
