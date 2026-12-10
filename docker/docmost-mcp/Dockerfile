# syntax=docker/dockerfile:1.7
#
# Docmost MCP, as upstream ships it, plus the sign-in upstream gets from a
# separate proxy container (nginx-hash-lock) on Yundera:
#   - nginx on 8000 in front of the app (moved to 8002): the settings page,
#     which holds your Docmost password, asks for a password (HTTP basic
#     auth); the MCP endpoints (/mcp, /sse, /messages) ask for a bearer token;
#   - supervisord to run both;
#   - one IceStore start script that makes the password and the token on
#     first start (kept in /data) and prints them in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/yundera/docmost-mcp:1.2.1

RUN apt-get update \
 && apt-get install -y --no-install-recommends nginx supervisor openssl \
 && rm -rf /var/lib/apt/lists/* /etc/nginx/sites-enabled/default

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY nginx.conf.tpl /etc/nginx/icestore.conf.tpl
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="docmost-mcp" \
      org.opencontainers.image.description="Docmost MCP with a password for its settings page and a bearer token for MCP" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PORT=8002
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8000/healthz || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
