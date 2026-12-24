# syntax=docker/dockerfile:1.7
#
# NutriTrace, as upstream ships it (Node, Debian), plus one IceStore start
# script that gives every install its own JWT_SECRET (made on the first
# start, kept next to the database) and allows sign-in cookies on a plain
# http address (INSECURE_COOKIES=1 unless you set it).
#
# Upstream only publishes `latest` and `dev`, so this follows `latest`;
# rebuild (workflow_dispatch) to pick up a new upstream release.
# auto-update: hold
FROM ghcr.io/traceapps/nutritrace:latest

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

ENV DB_PATH=/data/db/nutritrace.db \
    UPLOADS_PATH=/data/uploads

LABEL org.opencontainers.image.title="nutritrace" \
      org.opencontainers.image.description="NutriTrace with a per-install JWT secret, for plain http on a home server" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "index.js"]
