# syntax=docker/dockerfile:1.7
#
# Faved, as upstream ships it, plus one IceStore start script. Apache runs
# PHP as www-data, but ZimaOS makes the bind-mounted storage folder as root,
# so the database could not be written; the start script hands the folder to
# www-data before Apache starts.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM denho/faved:2.10.1

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="faved" \
      org.opencontainers.image.description="Faved with a writable storage folder on ZimaOS" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["docker-php-entrypoint", "apache2-foreground"]
