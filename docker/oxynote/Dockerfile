# syntax=docker/dockerfile:1.7
#
# Oxynote, as upstream ships it (Caddy, the web app, the API, the
# auth service and PostgreSQL in one image), plus one IceStore start script
# that gives the data folder ZimaOS makes (owned by root) to upstream's
# oxynote user, drops blank OXYNOTE_* settings (upstream refuses to boot on
# them), checks OXYNOTE_PUBLIC_URL and prints the first login in the
# CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/oxynote/oxynote:0.13.1

USER root
# Busybox's setpriv can't change user; util-linux's can.
RUN apk add --no-cache setpriv

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="oxynote" \
      org.opencontainers.image.description="Oxynote with a start script for ZimaOS folders and settings" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/tini", "--", "/usr/bin/node", "/oxynote/prod/launcher.mjs"]
