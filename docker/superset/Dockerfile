# syntax=docker/dockerfile:1.7
#
# Apache Superset, as upstream ships it, plus one IceStore start script: a
# per-install secret key and admin password, kept in /app/superset_home, the
# database upgrade and `superset init` on every start, and the admin account
# on the first start. The metadata database is SQLite in the same folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM apache/superset:6.1.0

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="superset" \
      org.opencontainers.image.description="Apache Superset with a per-install secret key and admin account" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/docker/entrypoints/run-server.sh"]
