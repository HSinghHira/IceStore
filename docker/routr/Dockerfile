# syntax=docker/dockerfile:1.7
#
# Routr (RoutrOne, the single-process SIP server) as upstream ships it, plus:
#   - PostgreSQL 16 (Alpine's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - Routr's own migrations (prisma) copied from upstream's migrations image;
#   - one IceStore start script that writes routr.yaml and makes the Data API
#     key and the password encryption key for this install.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM fonoster/routr-pgdata-migrations:3.1.4 AS img-migrations
FROM fonoster/routr-one:3.1.4

USER 0:0
RUN apk add --no-cache postgresql16 postgresql16-contrib postgresql16-client supervisor setpriv openssl tzdata curl bash libstdc++ \
 && addgroup -g 3000 routr && adduser -D -H -u 1000 -G routr -s /sbin/nologin routr
COPY --from=img-migrations /usr/local/bin/node /usr/local/bin/node
COPY --from=img-migrations /usr/local/lib/node_modules /usr/local/lib/node_modules
COPY --from=img-migrations /db /opt/routr-db
RUN ln -s /usr/local/lib/node_modules/prisma/build/index.js /usr/local/bin/prisma \
 && node /usr/local/bin/prisma --version

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/routr-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/routr-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="routr" \
      org.opencontainers.image.description="Routr SIP server with PostgreSQL inside and per-install keys" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8499/tcp 8499/udp 51907 8080
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
