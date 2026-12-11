# syntax=docker/dockerfile:1.7
#
# Pocket-Caddy, as upstream ships it, plus one IceStore start script.
# Upstream needs POCKET_CADDY_SECRET_KEY (it encrypts saved Caddy and Pocket
# ID credentials) and falls back to a fixed development key; here it is made
# once per install and kept in the data folder. The image runs as `node`
# (1000), so the start script fixes the owner of the folder ZimaOS makes and
# then drops to that user.
#
# Upstream only publishes `latest` and one `sha-<commit>` tag per build; the
# daily bumper (update-upstream.yml) moves the tag below to the commit tag
# `latest` points at.

FROM ghcr.io/dbondarchuk/pocket-caddy:sha-c0931a0
USER root
RUN apk add --no-cache setpriv

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="pocket-caddy" \
      org.opencontainers.image.description="Pocket-Caddy with a per-install secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8080
ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/icestore-init"]
CMD ["node", "server/dist/index.js"]
