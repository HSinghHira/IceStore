# syntax=docker/dockerfile:1.7
#
# Remark42, as upstream ships it, plus one IceStore start script that gives
# every install its own SECRET (made on first start, kept in /srv/var) and
# swaps the [ZIMAOS-IP-ADDRESS] placeholder for localhost until it is set.
# Then upstream's /init.sh runs as before.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM umputun/remark42:v1.18.0

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="remark42" \
      org.opencontainers.image.description="Remark42 with a per-install secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/srv/remark42", "server"]
