# syntax=docker/dockerfile:1.7
#
# GymCoach, as upstream ships it, plus:
#   - PostgreSQL 17 (Alpine's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that gives every install its own JWT secret and database password (made on first start, kept in /data) and keeps uploads in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/gymcoach-app/gymcoach:sha-b88d460

USER 0:0
RUN apk add --no-cache postgresql17 postgresql17-contrib postgresql17-client supervisor setpriv openssl tzdata curl bash

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/gymcoach-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/gymcoach-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="gymcoach" \
      org.opencontainers.image.description="GymCoach with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
