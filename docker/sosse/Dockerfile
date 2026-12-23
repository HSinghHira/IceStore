# syntax=docker/dockerfile:1.7
#
# SOSSE, as upstream ships it (the all-in-one image with PostgreSQL,
# nginx and Chromium inside), with one change: upstream makes the first
# admin as admin / admin. Here a small script makes it with a password
# made for this install, keeps it in /etc/sosse and shows it in the log.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM biolds/sosse:1.14.2

COPY icestore-admin.sh /usr/local/bin/icestore-admin
COPY icestore-start.sh /usr/local/bin/icestore-start
RUN set -eux; \
    chmod +x /usr/local/bin/icestore-admin /usr/local/bin/icestore-start; \
    grep -q '^/venv/bin/sosse-admin default_admin$' /run.sh; \
    sed -i 's#^/venv/bin/sosse-admin default_admin$#/usr/local/bin/icestore-admin#' /run.sh; \
    sed -i '/Default credentials/d' /run.sh; \
    # nginx stops at "Address family not supported" on hosts with IPv6
    # off; Docker publishes the port over IPv4 anyway.
    grep -q 'listen \[::\]:80 default_server;' /etc/nginx/sites-enabled/default; \
    sed -i '/listen \[::\]:80 default_server;/d' /etc/nginx/sites-enabled/default

LABEL org.opencontainers.image.title="sosse" \
      org.opencontainers.image.description="SOSSE with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["/usr/bin/bash", "/pg_run.sh"]
