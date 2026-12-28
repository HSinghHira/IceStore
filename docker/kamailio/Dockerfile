# syntax=docker/dockerfile:1.7
#
# Kamailio, as upstream ships it (ghcr.io/kamailio/kamailio), plus one IceStore start script
# that copies the default kamailio.cfg into the data folder on first start and
# runs Kamailio with it on SIP port 8422 (UDP and TCP).
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/kamailio/kamailio:6.1.6-trixie

USER 0:0
RUN mkdir -p /usr/local/share/icestore/kamailio && cp -a /etc/kamailio/. /usr/local/share/icestore/kamailio/
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="kamailio" \
      org.opencontainers.image.description="Kamailio with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["kamailio", "-DD", "-E"]
