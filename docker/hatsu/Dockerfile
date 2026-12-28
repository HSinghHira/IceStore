# syntax=docker/dockerfile:1.7
#
# Hatsu, as upstream ships it (ghcr.io/importantimport/hatsu), plus one IceStore start script
# that gives every install its own Admin API access token (made on first start,
# kept in /data), keeps the database in /data and prints the token in a
# CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/importantimport/hatsu:0.3.6

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="hatsu" \
      org.opencontainers.image.description="Hatsu with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/hatsu"]
