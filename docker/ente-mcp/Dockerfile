# syntax=docker/dockerfile:1.7
#
# ente-mcp for IceStore: a read-only MCP server for Ente Photos, reachable
# over the network.
#
# Upstream (github.com/anandhakrishnanaji/ente-mcp) is a Go program that only
# talks MCP over stdio and publishes no image. This image is upstream
# mcp-proxy (sparfenyuk/mcp-proxy, Python on Alpine), which runs ente-mcp as
# its stdio child and serves it as streamable HTTP (/mcp) and SSE (/sse),
# plus ente-mcp's own release binary for the build's CPU. nginx in front
# serves a status page on / and passes the MCP paths through, so the server
# answers on any address the box has, and ttyd shows `ente-mcp login` in the
# browser on /login/ (see icestore-init.sh).
#
# The daily bumper (update-upstream.yml) moves the mcp-proxy tag below.
# To update ente-mcp, change ENTE_MCP_VERSION (and x-casaos.version in the
# compose file), bump docker/ente-mcp/VERSION and rebuild.

FROM ghcr.io/sparfenyuk/mcp-proxy:v0.15.2-alpine

ARG ENTE_MCP_VERSION=0.1.0
ARG TARGETARCH

# Upstream's GoReleaser build: a static binary (CGO off), checked against the
# release's checksums.txt before it is installed.
ADD https://github.com/anandhakrishnanaji/ente-mcp/releases/download/v${ENTE_MCP_VERSION}/ente-mcp_${ENTE_MCP_VERSION}_linux_${TARGETARCH}.tar.gz /tmp/ente-mcp.tar.gz
ADD https://github.com/anandhakrishnanaji/ente-mcp/releases/download/v${ENTE_MCP_VERSION}/checksums.txt /tmp/checksums.txt
RUN set -eux; \
    want=$(grep " ente-mcp_${ENTE_MCP_VERSION}_linux_${TARGETARCH}.tar.gz\$" /tmp/checksums.txt | cut -d' ' -f1); \
    test -n "$want"; \
    echo "$want  /tmp/ente-mcp.tar.gz" | sha256sum -c -; \
    mkdir -p /tmp/ente-mcp /usr/share/licenses/ente-mcp; \
    tar -xzf /tmp/ente-mcp.tar.gz -C /tmp/ente-mcp; \
    install -m 0755 /tmp/ente-mcp/ente-mcp /usr/local/bin/ente-mcp; \
    cp /tmp/ente-mcp/LICENSE /usr/share/licenses/ente-mcp/LICENSE; \
    rm -rf /tmp/ente-mcp /tmp/ente-mcp.tar.gz /tmp/checksums.txt; \
    apk add --no-cache nginx ttyd tzdata; \
    ente-mcp nonsense 2>&1 | grep -q 'unknown command'

# Every path ente-mcp uses lives in /data, so the login survives updates.
# They are set here (not only in the start script) because `ente-mcp login`
# is run with `docker exec` or the app's terminal, which skip the start
# script. The device key is kept apart from the secrets file, as upstream
# asks: a container has no OS keyring, so the key file stands in for it.
ENV HOME=/data/home \
    XDG_CONFIG_HOME=/data/config \
    ENTE_MCP_SECRETS=/data/config/ente-mcp/secrets.json \
    ENTE_MCP_DEVICE_KEY_FILE=/data/device-key/device.key \
    ENTE_MCP_DOWNLOAD_DIR=/downloads

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY healthcheck.sh /usr/local/bin/ente-mcp-health
COPY login.sh /usr/local/bin/ente-mcp-login
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/ente-mcp-health /usr/local/bin/ente-mcp-login /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ente-mcp" \
      org.opencontainers.image.description="ente-mcp (read-only MCP server for Ente Photos) served over streamable HTTP and SSE by mcp-proxy" \
      org.opencontainers.image.version="${ENTE_MCP_VERSION}" \
      org.opencontainers.image.licenses="AGPL-3.0-only" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD /usr/local/bin/ente-mcp-health

# catatonit (from the mcp-proxy image) is PID 1: it passes signals on and
# reaps the processes the start script leaves behind.
ENTRYPOINT ["catatonit", "--", "/usr/local/bin/icestore-init"]
CMD []
