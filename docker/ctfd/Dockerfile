# syntax=docker/dockerfile:1.7
#
# CTFd, as upstream ships it (ctfd/ctfd), plus one IceStore start script
# that gives every install its own SECRET_KEY (made on first start, kept in
# /var/data) and keeps the SQLite database and uploads there too.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ctfd/ctfd:3.8.9

USER root

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ctfd" \
      org.opencontainers.image.description="CTFd with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/opt/CTFd/docker-entrypoint.sh"]
