# syntax=docker/dockerfile:1.7
#
# ONLYOFFICE Docs, as upstream ships it, plus one IceStore start script that
# keeps one JWT secret per install (made on first start, kept in
# /var/lib/onlyoffice). Upstream makes a new random one on every container
# recreate, which breaks Nextcloud and other integrations after each update.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM onlyoffice/documentserver:10.0.0.1

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="onlyoffice" \
      org.opencontainers.image.description="ONLYOFFICE Docs with a JWT secret kept per install" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
