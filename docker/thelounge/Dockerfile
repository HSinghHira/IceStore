# syntax=docker/dockerfile:1.7
#
# The Lounge, as upstream ships it, plus one IceStore start script. Upstream
# runs in private mode with no users, so nobody can sign in until someone
# runs `thelounge add` in a terminal. The start script makes the first user
# on first start, with a per-install password kept in the data folder, and
# prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM thelounge/thelounge:4.5.2

USER root
RUN apk add --no-cache su-exec
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="thelounge" \
      org.opencontainers.image.description="The Lounge with its first user made on first start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["start"]
