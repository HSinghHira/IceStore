# syntax=docker/dockerfile:1.7
#
# Activepieces, as upstream ships it, plus one IceStore start script.
# Upstream's docker-entrypoint.sh only makes the worker's AP_WORKER_TOKEN when
# AP_JWT_SECRET is set, so the single-container mode (PGLite + in-memory
# queue) crashes with "AP_WORKER_TOKEN is not set" without one. The script
# makes AP_JWT_SECRET once per install and keeps it in /root/.activepieces.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/activepieces/activepieces:0.95.0

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="activepieces" \
      org.opencontainers.image.description="Activepieces single-container mode with a per-install JWT secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream: ENTRYPOINT ["tini", "--", "./docker-entrypoint.sh"], no CMD.
ENTRYPOINT ["tini", "--", "/usr/local/bin/icestore-init"]
