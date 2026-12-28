# syntax=docker/dockerfile:1.7
#
# ShellHub, as upstream ships it, plus:
#   - PostgreSQL 18 (Alpine's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that runs PostgreSQL inside, and makes this install's API signing keys and SSH host key on the first start (kept in /data/keys).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM shellhubio/server:v0.33.0

USER 0:0
RUN apk add --no-cache postgresql18 postgresql18-contrib postgresql18-client supervisor setpriv openssl tzdata curl bash

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/shellhub-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/shellhub-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="shellhub" \
      org.opencontainers.image.description="ShellHub with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
