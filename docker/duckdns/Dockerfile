# syntax=docker/dockerfile:1.7
#
# DuckDNS, as linuxserver.io ships it, plus a small IceStore status page on port
# 8080: whether it runs, what to set up, and the end of its log. DuckDNS has no
# web page of its own, and ZimaOS needs one to open. The image also turns on the log file /config/duck.log.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/duckdns:b9e2cafd-ls153

RUN apk add --no-cache busybox-extras
COPY --chmod=755 root/ /
ENV LOG_FILE=true
ENV ICESTORE_STATUS_PORT=8080

LABEL org.opencontainers.image.title="duckdns" \
      org.opencontainers.image.description="DuckDNS with an IceStore status page" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream's own entrypoint, unchanged.
ENTRYPOINT ["/init"]
