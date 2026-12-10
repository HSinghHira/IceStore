# syntax=docker/dockerfile:1.7
#
# Servas, as upstream ships it (FrankenPHP with SQLite), plus one IceStore
# start script. Upstream asks people to run `php artisan key:generate` by
# hand after the first start; here APP_KEY is made once per install and kept
# next to the database.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM beromir/servas:1.2.0

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="servas" \
      org.opencontainers.image.description="Servas with a per-install app key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials \
    APP_NAME=Servas \
    APP_ENV=production \
    APP_DEBUG=false \
    DB_CONNECTION=sqlite \
    DB_DATABASE=/app/database/sqlite/database.sqlite \
    DB_FOREIGN_KEYS=true
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/docker-entrypoint.sh"]
