# syntax=docker/dockerfile:1.7
#
# Foodsoft, as upstream ships it, plus:
#   - MariaDB and Redis (Debian's packages) and supervisord, so the database
#     and the job queue upstream runs as other containers live in the same
#     one, next to upstream's web, worker and cron processes (its Procfile);
#   - one IceStore start script that makes SECRET_KEY_BASE, the database
#     password and the first admin password for this install (upstream's
#     seed data signs in as admin / secret), kept in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM foodcoops/foodsoft:4.9.2

USER 0:0
# Upstream's image is Debian 11 (bullseye), whose packages have moved to
# archive.debian.org.
RUN sed -i -e 's#deb.debian.org/debian-security#archive.debian.org/debian-security#' \
      -e 's#deb.debian.org/debian #archive.debian.org/debian #' \
      -e 's#security.debian.org/debian-security#archive.debian.org/debian-security#' /etc/apt/sources.list \
 && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99icestore-archive \
 && apt-get update \
 && apt-get install -y --no-install-recommends mariadb-server redis-server supervisor openssl \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /usr/src/app/tmp /usr/src/app/log \
 && chown -R nobody:nogroup /usr/src/app/tmp /usr/src/app/log

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/foodsoft-supervisord.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="foodsoft" \
      org.opencontainers.image.description="Foodsoft with MariaDB, Redis and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/foodsoft-supervisord.conf"]
