# syntax=docker/dockerfile:1.7
#
# mcp-uptime-kuma, as upstream ships it, plus one IceStore start script that
# runs it as a shared streamable HTTP server and gives every install its own
# bearer token (MCP_AUTH_TOKEN, made on first start, kept in /data). Without
# the token anyone who can reach the port could control Uptime Kuma.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM davidfuchs/mcp-uptime-kuma:0.18.0

# Upstream's image runs as node; the start script runs as root, as
# it did before, so it can write the bind folder ZimaOS makes as root.
USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="uptime-kuma-mcp" \
      org.opencontainers.image.description="Uptime Kuma MCP server over streamable HTTP with a per-install bearer token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["-t", "streamable-http"]
