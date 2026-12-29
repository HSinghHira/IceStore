# syntax=docker/dockerfile:1.7
#
# Doplarr, as linuxserver.io ships it, plus a small IceStore status page on port
# 8080: whether it runs, what to set up, and the end of its log. Doplarr has no
# web page of its own, and ZimaOS needs one to open. The image also keeps a log in /config/log/doplarr.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/doplarr_rs:v4.7.0-ls12

RUN apk add --no-cache busybox-extras
COPY --chmod=755 root/ /
RUN printf "svc-doplarr_rs-log\n" > /etc/s6-overlay/s6-rc.d/svc-doplarr_rs/producer-for && \
    sed -i "2a exec 2>&1" /etc/s6-overlay/s6-rc.d/svc-doplarr_rs/run
ENV ICESTORE_STATUS_PORT=8080

LABEL org.opencontainers.image.title="doplarr" \
      org.opencontainers.image.description="Doplarr with an IceStore status page" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream's own entrypoint, unchanged.
ENTRYPOINT ["/init"]
