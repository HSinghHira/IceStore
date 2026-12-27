# syntax=docker/dockerfile:1.7
#
# Tinyproxy, as kalaksi/tinyproxy ships it, plus one IceStore start script
# that makes a per-install proxy password on first start (kept in /data),
# hands it to the image as AUTH_USER/AUTH_PASSWORD and prints the login in a
# CREDENTIALS box. Without it the proxy would be open to anyone who can
# reach the port.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM kalaksi/tinyproxy:1.7

USER root
RUN apk add --no-cache su-exec
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="tinyproxy" \
      org.opencontainers.image.description="Tinyproxy with a per-install proxy password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8888
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD nc -z 127.0.0.1 8888 || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
