# syntax=docker/dockerfile:1.7
#
# Many Notes, as upstream ships it, plus one IceStore start script:
#
#   - Upstream's image has one Laravel APP_KEY and one Reverb secret baked
#     into /var/www/html/.env, the same for everybody. They are taken out of
#     .env here; the start script makes them once per install and keeps them
#     in the database folder.
#   - APP_URL is blanked in .env, so pages and assets follow the address the
#     browser used (upstream sets asset_url to APP_URL, which breaks every
#     device but the server on the default http://localhost).
#   - The start script runs as root only to give the ZimaOS bind folders to
#     www-data, then drops to www-data (upstream's user) and runs upstream's
#     own entrypoint and s6 /init.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM brufdev/many-notes:0.18

USER root
RUN sed -i -e '/^APP_KEY=/d' -e '/^REVERB_APP_SECRET=/d' -e 's|^APP_URL=.*|APP_URL=|' /var/www/html/.env \
 && grep -q '^APP_URL=$' /var/www/html/.env

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="many-notes" \
      org.opencontainers.image.description="Many Notes with a per-install Laravel APP_KEY" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# s6-overlay may mount a fresh /run; keep the banner file in /tmp.
ENV AIO_CRED_FILE=/tmp/icestore-credentials

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/init"]
