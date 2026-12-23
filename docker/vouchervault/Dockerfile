# syntax=docker/dockerfile:1.7
#
# VoucherVault in one container: upstream's image (Django, uWSGI, Celery
# worker and beat) plus Redis from Debian for Celery, which upstream runs as
# a second container. A start script (as root) hands the data folder to
# www-data, keeps a per-install SECRET_KEY (upstream makes a new one on every
# start, which signs everyone out), starts Redis, then runs upstream's
# entrypoint as www-data. The admin password upstream prints once in the
# log is replaced with a kept one, shown in the CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM l4rm4nd/vouchervault:1.32.2

USER root
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends redis-server \
 && rm -rf /var/lib/apt/lists/*
COPY icestore-start.sh /usr/local/bin/icestore-start
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-start /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="vouchervault" \
      org.opencontainers.image.description="VoucherVault with Redis inside and a per-install secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8000
VOLUME /opt/app/database
ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["/opt/app/docker/entrypoint.sh"]
