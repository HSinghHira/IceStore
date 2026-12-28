# syntax=docker/dockerfile:1.7
#
# Flare, as upstream ships it, plus:
#   - PostgreSQL 17 (Debian's package; upstream's compose file runs postgres
#     as a second container) and supervisord, so the database lives in the
#     same container, on 127.0.0.1 only;
#   - one IceStore start script that gives every install its own database
#     password and NEXTAUTH_SECRET (made on first start, kept in /data).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM debian:trixie-20261218-slim AS img-debian

FROM flintsh/flare:3.3.0

USER root
# Flare's image has no package manager; upstream's way to add Debian
# packages is to copy Debian over it first.
COPY --from=img-debian / /
RUN apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 supervisor openssl \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/flare-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/flare-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="flare" \
      org.opencontainers.image.description="Flare with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
