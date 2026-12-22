# syntax=docker/dockerfile:1.7
#
# ZimaTools for IceStore, in one container. Upstream's Docker install is two
# images that share one network namespace: zimatools-mcp (MCP server, REST
# API, GPU arbiter) and zimatools-web (the dashboard and a proxy on 8080).
# Both are node:22-bookworm-slim, so the web image's files are copied into
# the mcp image and the start script runs both. It also gives every install
# its own admin password and MCP token (upstream's Docker install has none,
# which blocks the dashboard and OAuth sign-in).
#
# The daily bumper (update-upstream.yml) moves both tags with `latest`.

FROM bobdivx/zimatools-web:sha-86edf65 AS img-web
FROM bobdivx/zimatools-mcp:sha-86edf65

COPY --from=img-web /srv /srv
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV ZIMATOOLS_DATA_DIR=/data \
    ZIMATOOLS_PORT=7334

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=5 \
    CMD node -e "fetch('http://127.0.0.1:8080/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

LABEL org.opencontainers.image.title="zimatools" \
      org.opencontainers.image.description="ZimaTools MCP server and dashboard in one container, with a per-install admin password and MCP token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app/apps/mcp
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "dist/index.js"]
