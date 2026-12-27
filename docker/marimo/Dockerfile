# syntax=docker/dockerfile:1.7
#
# marimo, as upstream ships it, plus one IceStore start script that makes
# a per-install access password on first start (kept in the data folder)
# and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/marimo-team/marimo:0.26.1

# The start script runs as root: the notebooks folder ZimaOS makes is root's.
USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/chmod", "+x", "/usr/local/bin/icestore-init", "/usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="marimo" \
      org.opencontainers.image.description="marimo with a per-install access password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
