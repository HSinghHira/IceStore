# syntax=docker/dockerfile:1.7
#
# fail2ban, as linuxserver.io ships it, plus a small IceStore status page on port
# 8549: whether it runs, what to set up, and the end of its log. fail2ban has no
# web page of its own, and ZimaOS needs one to open. The image also runs on the host network, so the page listens on 8549.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/fail2ban:1.1.0-r2-ls53

RUN apk add --no-cache busybox-extras
COPY --chmod=755 root/ /
COPY --chmod=755 icestore-jail.sh /custom-cont-init.d/90-icestore-jail
ENV ICESTORE_STATUS_PORT=8549

LABEL org.opencontainers.image.title="fail2ban" \
      org.opencontainers.image.description="fail2ban with an IceStore status page" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream's own entrypoint, unchanged.
ENTRYPOINT ["/init"]
