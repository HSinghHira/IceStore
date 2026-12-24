# syntax=docker/dockerfile:1.7
#
# WriteFreely for IceStore, as upstream ships it (SQLite build), plus one
# start script that sets the instance up on the first start (config.ini,
# keys, database, an admin account with a password made for this install)
# and keeps everything in /data. upstream otherwise needs an interactive
# `writefreely config start` and a separate MariaDB.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/writefreely/writefreely:v0.17.3

USER root
RUN apk add --no-cache su-exec openssl
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="writefreely" \
      org.opencontainers.image.description="WriteFreely with SQLite, set up on first start, with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /go
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
