# syntax=docker/dockerfile:1.7
#
# SerpBear, as upstream ships it, plus one IceStore start script that gives
# every install its own login password, SECRET and APIKEY (upstream's
# examples share fixed ones), kept in /app/data. It starts as root to give
# the data folder ZimaOS makes to upstream's nextjs user, then drops to it.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM towfiqi/serpbear:3.1.2

USER root
RUN apk add --no-cache su-exec

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="serpbear" \
      org.opencontainers.image.description="SerpBear with a per-install password, secret and API key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/entrypoint.sh", "npx", "concurrently", "node server.js", "node cron.js"]
