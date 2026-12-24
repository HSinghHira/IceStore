# syntax=docker/dockerfile:1.7
#
# PrivateBin, as upstream ships it, plus one IceStore start script. Upstream's
# image runs as nobody (65534:82) and expects /srv/data to belong to it; the
# folder ZimaOS makes for the bind mount belongs to root, so the script fixes
# the owner and then starts upstream's rc.local as 65534:82.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM privatebin/nginx-fpm-alpine:2.1.1

USER 0:0
RUN apk add --no-cache setpriv

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="privatebin" \
      org.opencontainers.image.description="PrivateBin with its data folder owner fixed on start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/etc/init.d/rc.local"]
