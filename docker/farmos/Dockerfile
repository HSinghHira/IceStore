# syntax=docker/dockerfile:1.7
#
# farmOS, as upstream ships it, plus:
#   - PostgreSQL and supervisord, so the database upstream runs as a second
#     container lives in the same one;
#   - one IceStore start script that makes the database password for this
#     install (kept in /data) and shows it in a CREDENTIALS box for the
#     farmOS installer.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM farmos/farmos:4.1.1

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata supervisor postgresql postgresql-contrib && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/farmos-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/farmos-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="farmos" \
      org.opencontainers.image.description="farmOS with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
