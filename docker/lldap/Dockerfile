# syntax=docker/dockerfile:1.7
#
# LLDAP, as upstream ships it, plus one IceStore start script that makes
# the JWT secret, the key seed and the admin password on first start (kept in the data folder)
# and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lldap/lldap:v0.6.4

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/chmod", "+x", "/usr/local/bin/icestore-init", "/usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="lldap" \
      org.opencontainers.image.description="LLDAP with per-install secrets and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
