# syntax=docker/dockerfile:1.7
#
# linuxserver's Calibre-Web image, as upstream ships it, plus:
#   - icestore-init: makes a password for this install (kept in
#     /config/icestore/secrets.env) and prints it in a CREDENTIALS box.
#   - s6 oneshot init-icestore-admin: after linuxserver makes app.db with
#     the default login admin / admin123, sets admin's password to that one,
#     once.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/calibre-web:0.6.27-ls413

COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN chmod +x /etc/s6-overlay/s6-rc.d/init-icestore-admin/run \
 && touch /etc/s6-overlay/s6-rc.d/user/contents.d/init-icestore-admin \
          /etc/s6-overlay/s6-rc.d/init-config-end/dependencies.d/init-icestore-admin

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="calibre-web" \
      org.opencontainers.image.description="Calibre-Web with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
ENTRYPOINT ["/usr/local/bin/icestore-init"]
