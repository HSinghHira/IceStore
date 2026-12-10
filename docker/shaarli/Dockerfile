# syntax=docker/dockerfile:1.7
#
# Shaarli, as upstream ships it, plus one IceStore start script that gives
# the data and cache folders (root-owned when ZimaOS makes them) to the
# nginx user that php-fpm runs as, then starts upstream's s6 services.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/shaarli/shaarli:v0.16.11

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="shaarli" \
      org.opencontainers.image.description="Shaarli that can write the folders ZimaOS makes" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/s6-svscan", "/etc/services.d"]
