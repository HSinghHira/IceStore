# syntax=docker/dockerfile:1.7
#
# Twenty, as upstream ships it, plus PostgreSQL inside and one IceStore
# start script: per-install secrets and database password, made on the first
# start and kept in /data. supervisord runs PostgreSQL and Twenty.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM twentycrm/twenty:v2.75.0

USER root
RUN apk add --no-cache postgresql17 postgresql17-contrib postgresql17-client supervisor setpriv openssl bash tzdata curl redis

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/twenty-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/twenty-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="twenty" \
      org.opencontainers.image.description="Twenty with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
