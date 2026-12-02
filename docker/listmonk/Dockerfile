# syntax=docker/dockerfile:1.7
#
# listmonk, as upstream ships it, plus:
#   - PostgreSQL 17 (Alpine's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password and admin password (made on first start, kept in /data) and
#     prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM listmonk/listmonk:v6.2.0

RUN apk add --no-cache bash postgresql17 postgresql17-client supervisor setpriv openssl curl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/listmonk-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/listmonk-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="listmonk" \
      org.opencontainers.image.description="listmonk with PostgreSQL inside and a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 9000
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:9000/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
