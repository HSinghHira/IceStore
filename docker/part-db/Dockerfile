# syntax=docker/dockerfile:1.7
#
# Part-DB, as upstream ships it, plus one IceStore start script that gives
# every install its own APP_SECRET and first admin password (upstream's
# example has APP_SECRET=CHANGE_ME), kept in var/db, and turns on upstream's
# automatic database migration so no console command is needed.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM jbtronics/part-db1:v2.22.0

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="part-db" \
      org.opencontainers.image.description="Part-DB with a per-install secret and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["partdb-entrypoint.sh", "/usr/local/bin/apache2-foreground"]
