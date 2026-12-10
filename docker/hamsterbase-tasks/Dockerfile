# syntax=docker/dockerfile:1.7
#
# HamsterBase Tasks, as upstream ships it (the web app plus its small sync
# server), plus one IceStore start script. Upstream's server makes a new
# AUTH_TOKEN on every start when none is set, so synced devices lose access
# after each restart; here it is made once per install and kept in the data
# folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM hamsterbase/tasks:2026.05.2700

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="hamsterbase-tasks" \
      org.opencontainers.image.description="HamsterBase Tasks with a per-install sync token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "server.js"]
