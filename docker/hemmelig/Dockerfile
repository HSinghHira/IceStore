# syntax=docker/dockerfile:1.7
#
# Hemmelig, as upstream ships it (hemmeligapp/hemmelig), plus one IceStore start script
# that gives every install its own BETTER_AUTH_SECRET (made on first start,
# kept in /app/database).
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM hemmeligapp/hemmelig:v7.6.1

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="hemmelig" \
      org.opencontainers.image.description="Hemmelig with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/docker-entrypoint.sh"]
