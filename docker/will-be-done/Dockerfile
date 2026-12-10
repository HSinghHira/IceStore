# syntax=docker/dockerfile:1.7
#
# Will Be Done, as upstream ships it, plus one IceStore start script.
# Calendar sync stays off upstream until WBD_CALENDAR_ENCRYPTION_KEY is set;
# here that key is made once per install and kept in the data folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/will-be-done/will-be-done:0.17.0

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="will-be-done" \
      org.opencontainers.image.description="Will Be Done with calendar sync turned on" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["bun", "--preload", "/app/apps/api/src/instrument.ts", "/app/apps/api/src/start.ts"]
