# syntax=docker/dockerfile:1.7
#
# HAProxy, as upstream ships it (haproxy), plus one IceStore start script
# that writes a starter haproxy.cfg (statistics page and one example front end)
# into /data on first start, gives the statistics page its own password
# and prints it in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM haproxy:3.5.2

USER 0:0
COPY haproxy.cfg /usr/local/share/icestore/haproxy.cfg
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="haproxy" \
      org.opencontainers.image.description="HAProxy with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["docker-entrypoint.sh", "haproxy", "-f", "/data/haproxy.cfg"]
