# syntax=docker/dockerfile:1.7
#
# Receipt Wrangler, as upstream ships it, plus:
#   - PostgreSQL, Redis and supervisord, so the database and Redis upstream
#     runs as other containers live in the same one;
#   - one IceStore start script that gives every install its own encryption
#     key, secret key and database password (made on the first start, kept
#     in /data).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM noah231515/receipt-wrangler:v7.4.1

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata supervisor postgresql postgresql-contrib redis-server && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/receipt-wrangler-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/receipt-wrangler-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="receipt-wrangler" \
      org.opencontainers.image.description="Receipt Wrangler with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
