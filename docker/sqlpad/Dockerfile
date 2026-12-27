# syntax=docker/dockerfile:1.7
#
# SQLPad, as upstream ships it (sqlpad/sqlpad), plus one IceStore start script
# that gives every install its own admin password and cookie secret (made on
# first start, kept in /var/lib/sqlpad) and prints the login in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM sqlpad/sqlpad:7.5.7

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="sqlpad" \
      org.opencontainers.image.description="SQLPad with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/docker-entrypoint"]
