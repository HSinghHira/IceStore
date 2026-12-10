# syntax=docker/dockerfile:1.7
#
# Gerbera, as upstream ships it, plus one IceStore start script and a
# config hook. Upstream's entrypoint makes config.xml on the first start
# with the web page's sign-in off (and gerbera/gerbera when turned on);
# the hook below turns sign-in on with a password made for this install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM gerbera/gerbera:3.3.0
USER root
RUN apk add --no-cache openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY gerbera_config.sh /mnt/customization/shell/gerbera_config.sh
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh /mnt/customization/shell/gerbera_config.sh

LABEL org.opencontainers.image.title="gerbera" \
      org.opencontainers.image.description="Gerbera with web sign-in on and a per-install password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV IMAGE_PORT=7221 \
    AIO_CRED_FILE=/tmp/icestore-credentials
ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/icestore-init"]
CMD ["/bin/sh", "-c", "gerbera --port ${IMAGE_PORT} --config /var/run/gerbera/config.xml"]
