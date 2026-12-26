# syntax=docker/dockerfile:1.7
#
# ZenTao, as upstream's easysoft/zentao image ships it: Apache, PHP, its
# own MariaDB and the zbox daemon under s6, all in one container. IceStore
# adds one start script: it turns on the built-in database and replaces
# the database's shipped root password (the same for every install of the
# image) with one made for this install, and drops the image's anonymous
# database accounts.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM easysoft/zentao:23.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="zentao" \
      org.opencontainers.image.description="ZenTao project management with its built-in database and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
