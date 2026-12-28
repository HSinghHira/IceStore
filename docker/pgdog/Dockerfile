# syntax=docker/dockerfile:1.7
#
# PgDog, as upstream ships it (ghcr.io/pgdogdev/pgdog), plus one IceStore start script
# that writes pgdog.toml and users.toml from the app settings on the first
# start (unless you put your own in the data folder), and gives every
# install its own admin database password, kept in the data folder.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/pgdogdev/pgdog:0.1.69

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="pgdog" \
      org.opencontainers.image.description="PgDog with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["pgdog", "-c", "/data/pgdog.toml", "-u", "/data/users.toml"]
