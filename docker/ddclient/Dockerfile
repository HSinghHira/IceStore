# syntax=docker/dockerfile:1.7
#
# DDclient, as linuxserver.io ships it, plus a small IceStore status page on port
# 8080: whether it runs, what to set up, and the end of its log. DDclient has no
# web page of its own, and ZimaOS needs one to open. The image also keeps a log in /config/log/ddclient.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/ddclient:v4.0.0-ls242

RUN apk add --no-cache busybox-extras
COPY --chmod=755 root/ /
RUN printf "svc-ddclient-log\n" > /etc/s6-overlay/s6-rc.d/svc-ddclient/producer-for && \
    sed -i "2a exec 2>&1" /etc/s6-overlay/s6-rc.d/svc-ddclient/run
ENV ICESTORE_STATUS_PORT=8080

LABEL org.opencontainers.image.title="ddclient" \
      org.opencontainers.image.description="DDclient with an IceStore status page" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream's own entrypoint, unchanged.
ENTRYPOINT ["/init"]
