# syntax=docker/dockerfile:1.7
#
# Guacamole all-in-one (flcontainers: guacd, Tomcat with the web app, and
# PostgreSQL, run by supervisord), as upstream ships it, plus one IceStore
# start script that replaces the well-known guacadmin/guacadmin login with a
# password made for each install (kept in /config/icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM flcontainers/guacamole:1.6.0

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="guacamole" \
      org.opencontainers.image.description="Apache Guacamole all-in-one with a per-install guacadmin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
