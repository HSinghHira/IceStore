# syntax=docker/dockerfile:1.7
#
# OpenSIPS, as upstream ships it (opensips/opensips), plus one IceStore start script
# that copies the default opensips.cfg into the data folder on first start, set
# to listen on SIP port 8423 on every address, and runs OpenSIPS with it.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM opensips/opensips:4.0

USER 0:0
RUN mkdir -p /usr/local/share/icestore/opensips && cp -a /etc/opensips/. /usr/local/share/icestore/opensips/
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="opensips" \
      org.opencontainers.image.description="OpenSIPS with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/sbin/opensips", "-F", "-f", "/data/opensips.cfg"]
