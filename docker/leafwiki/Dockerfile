# syntax=docker/dockerfile:1.7
#
# LeafWiki, as upstream ships it, plus one IceStore start script that makes
# the first admin password, the JWT signing secret and the TOTP encryption
# key once per install and keeps them in /app/data. Upstream needs the
# password and secret set by hand. The password is shown in the CREDENTIALS
# banner.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/perber/leafwiki:v0.15.1

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# LeafWiki's default data dir is ./data relative to /app.
ENV LEAFWIKI_DATA_DIR=/app/data

LABEL org.opencontainers.image.title="leafwiki" \
      org.opencontainers.image.description="LeafWiki with per-install admin password and secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
