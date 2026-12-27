# syntax=docker/dockerfile:1.7
#
# Video Duplicate Finder, as jlesage ships it, plus one IceStore start script that makes a
# login for the web GUI on first start (kept in /config/.icestore-secrets.env)
# and prints it in a CREDENTIALS box. Then jlesage's /init runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM jlesage/video-duplicate-finder:v26.12.2

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# The image sets both to 0, so a default in the start script would never
# apply: https with a self-signed certificate and a login page for the GUI.
# /init clears /run and /tmp, so the CREDENTIALS banner file lives in /config.
ENV SECURE_CONNECTION=1 \
    AIO_CRED_FILE=/config/.icestore-credentials \
    WEB_AUTHENTICATION=1

LABEL org.opencontainers.image.title="video-duplicate-finder" \
      org.opencontainers.image.description="Video Duplicate Finder in the browser with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
