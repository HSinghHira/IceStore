# syntax=docker/dockerfile:1.7
#
# Versity S3 Gateway, as upstream ships it, plus one IceStore start script
# that gives every install its own root access key and secret (made on first
# start, kept in /iam), serves a folder as S3 with the built-in WebUI, and
# tells the WebUI the gateway address your browser uses.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM versity/versitygw:v1.11.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="versitygw" \
      org.opencontainers.image.description="Versity S3 Gateway with per-install root keys and the WebUI on" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
