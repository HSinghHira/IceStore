# syntax=docker/dockerfile:1.7
#
# Passbolt CE, as upstream ships it (nginx, php-fpm and cron under
# supervisord; its entrypoint makes the server GPG key, JWT keys and a
# self-signed certificate, then installs or migrates), plus:
#   - MariaDB (Debian's package) as one more supervisord program, so the
#     database upstream runs as a second container lives in the same one;
#   - one IceStore start script that makes the database password on the first
#     start (kept in /data) and runs MariaDB for upstream's install step;
#   - a small supervisord shim: upstream's entrypoint ends with
#     `exec /usr/bin/supervisord -n`, and the shim makes the first admin's
#     sign-up link once, stops that MariaDB and starts the real supervisord,
#     which runs MariaDB from then on.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM passbolt/passbolt:5.19.0-1-ce

USER 0:0
RUN apt-get update \
 && apt-get install -y --no-install-recommends mariadb-server mariadb-client \
 && rm -rf /var/lib/apt/lists/* /var/lib/mysql/* \
 && mv /usr/bin/supervisord /usr/bin/supervisord.real
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord-shim.sh /usr/bin/supervisord
COPY mariadb.conf /etc/supervisor/conf.d/mariadb.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/bin/supervisord

LABEL org.opencontainers.image.title="passbolt" \
      org.opencontainers.image.description="Passbolt CE with MariaDB inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80 443
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/docker-entrypoint.sh"]
