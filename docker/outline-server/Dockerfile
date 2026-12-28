# syntax=docker/dockerfile:1.7
#
# Outline Server (Shadowbox), as upstream ships it, plus openssl and one
# IceStore start script that does what upstream's install_server.sh does on a
# host: a self-signed certificate and a random API prefix for the management
# API (made on the first start, kept in /data), the server config with the
# access-key port, and the line to paste into Outline Manager.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM quay.io/outline/shadowbox:v1.13.0

USER 0:0
RUN apk add --no-cache openssl
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="outline-server" \
      org.opencontainers.image.description="Outline Server (Shadowbox) with its install-script setup built in" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/cmd.sh"]
