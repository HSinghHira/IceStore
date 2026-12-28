# syntax=docker/dockerfile:1.7
#
# LittleLink, as upstream ships it (nginx), plus one IceStore start script
# that serves the LittleLink release page with nginx, copied into /data/site on
# first start so you can edit it.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM nginx:1.31.11-alpine

USER 0:0
# LittleLink publishes no image: its release is a static page, served here
# by nginx. To update, change LITTLELINK_REF (and x-casaos.version).
ARG LITTLELINK_REF=v3.7.0
ADD https://github.com/sethcottle/littlelink/archive/refs/tags/${LITTLELINK_REF}.tar.gz /tmp/littlelink.tar.gz
RUN mkdir -p /usr/local/share/icestore/site \
 && tar -xzf /tmp/littlelink.tar.gz -C /usr/local/share/icestore/site --strip-components=1 \
 && rm -f /tmp/littlelink.tar.gz \
 && test -f /usr/local/share/icestore/site/index.html
COPY default.conf /etc/nginx/conf.d/default.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="littlelink" \
      org.opencontainers.image.description="LittleLink with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/docker-entrypoint.sh", "nginx", "-g", "daemon off;"]
