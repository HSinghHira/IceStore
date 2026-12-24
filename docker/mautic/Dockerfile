# syntax=docker/dockerfile:1.7
#
# Mautic for IceStore, in one container. Upstream runs the same image three
# times (web, cron and worker roles) next to a MySQL container. Here
# supervisord runs all three roles plus MariaDB from Debian's packages, and
# icestore-init.sh makes the database password and the first admin on the
# first start.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM mautic/mautic:7.2.4-apache

USER root
RUN set -eux; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends mariadb-server openssl; \
    rm -rf /var/lib/apt/lists/* /var/lib/mysql/*; \
    mariadbd --version

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-svc.sh /usr/local/bin/icestore-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/icestore-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mautic" \
      org.opencontainers.image.description="Mautic web, cron and worker with MariaDB inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/s/login || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
