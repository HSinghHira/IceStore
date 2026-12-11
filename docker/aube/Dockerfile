# syntax=docker/dockerfile:1.7
#
# Aube, as upstream ships it, plus a sign-in in front of it. Upstream runs
# Aube behind a separate sign-in container (AppShield) and Aube has no login
# of its own, yet it holds your LLM key and connections to your mail and
# calendar. This image adds:
#   - nginx on 8080 with a password (HTTP basic auth) in front of Aube on
#     8081; Aube's MCP endpoints (/mcp, /mcp/admin) keep their own bearer
#     tokens and skip the password, so other assistants can still call them;
#   - supervisord to run both;
#   - one IceStore start script that makes the password on first start
#     (kept in /data) and prints it in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/worph/aube:1.2.2

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends nginx supervisor openssl curl \
 && rm -rf /var/lib/apt/lists/* /etc/nginx/sites-enabled/default

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY nginx.conf /etc/nginx/conf.d/aube.conf
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="aube" \
      org.opencontainers.image.description="Aube with a password sign-in in front" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AUBE_PORT=8081
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8081/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
