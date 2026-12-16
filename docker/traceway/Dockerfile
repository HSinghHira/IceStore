# syntax=docker/dockerfile:1.7
#
# Traceway (single-container SQLite build), as upstream ships it, plus one
# IceStore start script that gives every install its own JWT_SECRET (upstream
# needs one and has no default) and prints the sign-up address in the
# CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/tracewayapp/traceway:v2.1.21-sqlite

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# Upstream's telemetry cache default (512 MB per connection, up to 4 GB in
# all) is sized for a big dedicated machine; 64 keeps it near 512 MB, inside
# the app's memory limit. Set SQLITE_CACHE_SIZE_MB in the app settings to
# change it. Only port 80 is published, so only it is opened.
ENV SQLITE_CACHE_SIZE_MB=64 \
    PORTS=80

LABEL org.opencontainers.image.title="traceway" \
      org.opencontainers.image.description="Traceway (SQLite) with a per-install JWT secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/traceway"]
