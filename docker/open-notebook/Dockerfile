# syntax=docker/dockerfile:1.7
#
# Open Notebook's single-container image (SurrealDB, API, worker and web UI in
# one), as upstream ships it, plus one IceStore start script that gives every
# install its own encryption key and app password (made on first start, kept
# in the data folder, the password shown in the CREDENTIALS box).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lfnovo/open_notebook:1.16.0-single

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# The embedded SurrealDB always starts as root / root (upstream's
# supervisord.conf), so these are fixed, not secrets; the database only
# listens inside the container. API_URL=/api makes the browser send API calls
# to the page's own address (Next.js passes /api/* on to port 5055), so only
# one port is needed and any address or reverse proxy works.
ENV SURREAL_URL=ws://localhost:8000/rpc \
    SURREAL_USER=root \
    SURREAL_PASSWORD=root \
    SURREAL_NAMESPACE=open_notebook \
    SURREAL_DATABASE=open_notebook \
    API_URL=/api

LABEL org.opencontainers.image.title="open-notebook" \
      org.opencontainers.image.description="Open Notebook with a per-install encryption key and password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
