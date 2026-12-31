# syntax=docker/dockerfile:1.7
#
# Snipo, as upstream ships it, plus one IceStore start script that makes the
# master password, the session secret and the encryption salt once per
# install and keeps them in /data. Upstream needs all three set by hand.
# The password is shown in the CREDENTIALS banner. It runs as root so it can
# write the root-owned folder ZimaOS makes.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/mohamedelashri/snipo:2.2.10

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="snipo" \
      org.opencontainers.image.description="Snipo with a per-install password and secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/snipo", "serve"]
