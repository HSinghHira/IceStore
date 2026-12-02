# syntax=docker/dockerfile:1.7
#
# Miniflux, as upstream ships it, plus:
#   - PostgreSQL 17 (Alpine's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that gives every install its own admin
#     password (made on first start, kept in /data) and prints the login in
#     a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM miniflux/miniflux:2.3.6

USER root
RUN apk add --no-cache bash postgresql17 postgresql17-client supervisor setpriv openssl curl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/miniflux-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/miniflux-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="miniflux" \
      org.opencontainers.image.description="Miniflux with PostgreSQL inside and a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD /usr/bin/miniflux -healthcheck http://127.0.0.1:8080/healthcheck || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
