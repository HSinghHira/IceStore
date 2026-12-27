# syntax=docker/dockerfile:1.7
#
# Keycloak, as upstream ships it, plus one IceStore start script that makes
# a per-install admin password on first start (kept in the data folder)
# and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM keycloak/keycloak:26.8.4

# The start script runs as root: the data folder ZimaOS makes is root's.
USER root
# The CREDENTIALS banner needs awk, which this image lacks: add a static
# busybox for it.
COPY --from=busybox:1.38.0-musl /bin/busybox /usr/local/bin/busybox
RUN ["/usr/local/bin/busybox", "ln", "-s", "/usr/local/bin/busybox", "/usr/local/bin/awk"]
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/chmod", "+x", "/usr/local/bin/icestore-init", "/usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="keycloak" \
      org.opencontainers.image.description="Keycloak with its own database and a per-install admin login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
