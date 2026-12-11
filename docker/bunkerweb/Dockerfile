# syntax=docker/dockerfile:1.7
#
# BunkerWeb all-in-one, as upstream ships it (BunkerWeb, scheduler, web UI
# and Redis under supervisord), plus one IceStore start script. Upstream runs
# as nginx (uid/gid 101) and needs /data to be writable by that group; ZimaOS
# makes the bind folder as root, so the start script gives it to group nginx
# and then runs upstream's entrypoint as nginx.

FROM bunkerity/bunkerweb-all-in-one:1.6.20
USER root
RUN apk add --no-cache setpriv

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod 755 /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh && \
    chmod 644 /usr/local/lib/icestore/lib.sh

LABEL org.opencontainers.image.title="bunkerweb" \
      org.opencontainers.image.description="BunkerWeb all-in-one with the data folder made ready for its nginx user" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/share/bunkerweb/all-in-one/entrypoint.sh"]
