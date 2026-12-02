# syntax=docker/dockerfile:1.7
#
# Blinko, as upstream ships it, plus:
#   - PostgreSQL 17 (Alpine's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that gives every install its own
#     NEXTAUTH_SECRET and database password (made on first start, kept in
#     /data).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM blinkospace/blinko:1.8.9

RUN apk add --no-cache bash postgresql17 postgresql17-client supervisor setpriv openssl curl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/blinko-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/blinko-svc

LABEL org.opencontainers.image.title="blinko" \
      org.opencontainers.image.description="Blinko with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 1111
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:1111/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
