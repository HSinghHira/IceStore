# syntax=docker/dockerfile:1.7
#
# Flame, as upstream ships it (the multi-arch build), plus one IceStore start
# script that gives every install its own password instead of the image's
# PASSWORD=flame_password.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM pawelmalak/flame:multiarch2.4.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="flame" \
      org.opencontainers.image.description="Flame start page with a per-install password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PASSWORD=

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["docker-entrypoint.sh", "sh", "-c", "chown -R node /app/data && node server.js"]
