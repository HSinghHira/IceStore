# syntax=docker/dockerfile:1.7
#
# FreeScout in one container: the nfrastack image (nginx, PHP-FPM, the
# queue worker and scheduler under its own s6 init, Alpine; upstream
# FreeScout points to it for Docker) plus MariaDB from Alpine for the
# database container its compose file adds. One start script makes the
# database password and the admin password on first start and starts
# MariaDB before the image's init, which waits for it, migrates and makes
# the admin. Everything lives in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM nfrastack/freescout:2.2.31

USER root
RUN apk add --no-cache mariadb mariadb-client openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="freescout" \
      org.opencontainers.image.description="FreeScout help desk with MariaDB in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1/login || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/init"]
