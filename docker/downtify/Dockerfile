# syntax=docker/dockerfile:1.7
#
# Downtify, as upstream ships it, plus one IceStore start script that puts the
# first-start login (admin / downtify) in the CREDENTIALS box, so IceDash
# shows it. Nothing about the app itself changes.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/henriquesebastiao/downtify:3.16.1

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="downtify" \
      org.opencontainers.image.description="Downtify with its first-start login shown in the CREDENTIALS box" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream's entrypoint is tini running ./entrypoint.sh (WORKDIR /downtify).
ENTRYPOINT ["/sbin/tini", "-g", "--", "/usr/local/bin/icestore-init"]
CMD ["./entrypoint.sh"]
