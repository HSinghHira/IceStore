# syntax=docker/dockerfile:1.7
#
# PufferPanel, as upstream ships it, plus one IceStore start script that
# makes the first admin account with a per-install password (shown in the
# CREDENTIALS box), so nobody has to run `pufferpanel user add` by hand.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM pufferpanel/pufferpanel:3.0.9

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="pufferpanel" \
      org.opencontainers.image.description="PufferPanel with its first admin made on first start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
