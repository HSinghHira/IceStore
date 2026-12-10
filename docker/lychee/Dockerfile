# syntax=docker/dockerfile:1.7
#
# Lychee, as upstream ships it (FrankenPHP + Octane), run as one container
# with SQLite and the sync queue, plus one IceStore start script that makes
# APP_KEY and the first admin for each install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lycheeorg/lychee:v7.13.1

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh \
 && command -v gosu >/dev/null && command -v curl >/dev/null

LABEL org.opencontainers.image.title="lychee" \
      org.opencontainers.image.description="Lychee with SQLite, a per-install APP_KEY and admin" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/entrypoint.sh", "php", "artisan", "octane:start", "--server=frankenphp", "--host=0.0.0.0", "--port=8000"]
