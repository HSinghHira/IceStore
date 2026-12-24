# syntax=docker/dockerfile:1.7
#
# Pelican Panel, as upstream ships it, plus one IceStore start script. The
# folders ZimaOS makes for the volumes belong to root, but the panel runs as
# www-data, so the script hands them over and starts upstream's entrypoint as
# www-data. Caddy listens on port 80 (BEHIND_PROXY), so APP_URL can carry the
# ZimaOS port without changing the port inside.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/pelican/panel:v1.0.1

USER root
RUN apk add --no-cache bash setpriv openssl curl ca-certificates tzdata

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="pelican-panel" \
      org.opencontainers.image.description="Pelican Panel with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
