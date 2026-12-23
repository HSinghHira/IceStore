# syntax=docker/dockerfile:1.7
#
# EverShop, as upstream ships it, plus:
#   - PostgreSQL 16 (Alpine's package; upstream's compose file runs
#     postgres:16) and supervisord, so the database upstream runs as a second
#     container lives in the same one;
#   - uploaded media (/app/media) pointed into /data;
#   - one IceStore start script that makes the database password and the
#     first admin password on first start, keeps them in /data and prints the
#     login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM evershop/evershop:2.4.0

USER root
RUN apk add --no-cache postgresql16 postgresql16-contrib postgresql16-client \
      supervisor setpriv openssl tzdata bash sed curl && \
    rm -rf /app/media && ln -s /data/media /app/media

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/evershop-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/evershop-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="evershop" \
      org.opencontainers.image.description="EverShop with PostgreSQL inside and a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV DB_HOST=127.0.0.1 DB_PORT=5432 DB_USER=evershop DB_NAME=evershop
EXPOSE 3000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
