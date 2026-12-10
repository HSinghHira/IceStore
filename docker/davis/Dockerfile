# syntax=docker/dockerfile:1.7
#
# Davis (standalone: Caddy + PHP-FPM under supervisord), as upstream ships
# it, plus one IceStore start script. Upstream's .env holds a fixed
# APP_SECRET and the admin password "test", and expects MariaDB; here the
# secret and admin password are made once per install, SQLite in /data is
# the default, and the database is migrated on every start.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/tchapi/davis-standalone:5.6.4

# PHP-FPM drops the container's environment by default; keep it so the
# settings people add in the app settings reach Davis.
RUN printf '[www]\nclear_env = no\n' > /usr/local/etc/php-fpm.d/zzzzz-icestore.conf

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="davis" \
      org.opencontainers.image.description="Davis with SQLite and a per-install secret and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 9000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisord.conf"]
