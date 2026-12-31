# syntax=docker/dockerfile:1.7
#
# Hatchet Lite, as upstream ships it (engine, API and dashboard in one
# image), plus:
#   - PostgreSQL 16 (Alpine's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password and admin password (made on first start, kept in /data), fills
#     in the server address and prints the login in a CREDENTIALS box.
# Hatchet makes its own encryption keys and cookie secrets in /data/config
# on the first start (hatchet-admin quickstart).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/hatchet-dev/hatchet/hatchet-lite:v0.126.10

USER 0:0
RUN apk add --no-cache postgresql16 postgresql16-contrib postgresql16-client supervisor setpriv openssl tzdata curl bash

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/hatchet-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/hatchet-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="hatchet" \
      org.opencontainers.image.description="Hatchet Lite with PostgreSQL inside and a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8888 8428
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
