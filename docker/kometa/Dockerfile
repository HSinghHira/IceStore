# syntax=docker/dockerfile:1.7
#
# Kometa, as linuxserver.io ships it, plus a small IceStore status page on port
# 8080: whether it runs, what to set up, and the end of its log. Kometa has no
# web page of its own, and ZimaOS needs one to open. The image also waits for config.yml instead of stopping.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/kometa:v3.0.0-ls11

RUN apk add --no-cache busybox-extras
COPY --chmod=755 root/ /
# Upstream stops the whole container when config.yml is missing; wait instead,
# so the status page can say what to do.
RUN sed -i 's/^\([[:space:]]*\)s6-rc -bad change$/\1exec sleep infinity/' /etc/s6-overlay/s6-rc.d/svc-kometa/run && \
    grep -q "exec sleep infinity" /etc/s6-overlay/s6-rc.d/svc-kometa/run
ENV ICESTORE_STATUS_PORT=8080

LABEL org.opencontainers.image.title="kometa" \
      org.opencontainers.image.description="Kometa with an IceStore status page" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream's own entrypoint, unchanged.
ENTRYPOINT ["/init-kometa"]
