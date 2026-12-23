# syntax=docker/dockerfile:1.7
#
# Tailscale HTTPS Manager, as upstream ships it, plus one IceStore start script
# that gives every install its own session secret and (when MANAGER_PASSWORD is
# blank) its own login password, both kept in /data. Upstream refuses to start
# without them and makes neither itself.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/billyj80/tailscale-https-manager:3.3

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV CONFIG_DIR=/data

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD wget -q -O /dev/null -T 3 http://127.0.0.1:8080/api/health || exit 1

LABEL org.opencontainers.image.title="tailscale-https-manager" \
      org.opencontainers.image.description="Tailscale HTTPS Manager with a per-install session secret and password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "server.js"]
