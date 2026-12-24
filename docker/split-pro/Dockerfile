# syntax=docker/dockerfile:1.7
#
# SplitPro, as upstream ships it (Next.js on Alpine), plus:
#   - PostgreSQL 18 with pg_cron (Alpine's packages; upstream's compose file
#     runs postgres with pg_cron as a second container) and supervisord, so
#     the database lives in the same container;
#   - one IceStore start script that gives every install its own database
#     password and NEXTAUTH_SECRET (made on first start, kept in /data).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ossapps/splitpro:v2.2.0

USER root
RUN apk add --no-cache postgresql18 postgresql18-contrib postgresql-pg_cron supervisor setpriv openssl bash

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/splitpro-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/splitpro-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="split-pro" \
      org.opencontainers.image.description="SplitPro with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:3000/api/healthz || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
