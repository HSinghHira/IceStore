# syntax=docker/dockerfile:1.7
#
# Hasura, as upstream ships it, plus:
#   - PostgreSQL 16 and supervisord, so the database upstream runs as a second
#     container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password and secrets (made on first start, kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM hasura/graphql-engine:v2.51.10

RUN apt-get update && \
    apt-get install -y --no-install-recommends postgresql-16 supervisor openssl curl && \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/hasura-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/hasura-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="hasura" \
      org.opencontainers.image.description="Hasura GraphQL Engine with PostgreSQL inside and a per-install admin secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/healthz || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
