# syntax=docker/dockerfile:1.7
#
# Frappe Helpdesk in one container: upstream's helpdesk image (Frappe bench
# with Helpdesk and Telephony, nginx and Node, Debian 13) plus MariaDB 11.8
# and Redis from Debian and supervisord, for the eleven services of
# frappe_docker's pwd.yml: database, two Redis, configurator, site
# creation, gunicorn, websocket, workers, scheduler and nginx.
#
# One start script makes the MariaDB root password and the Administrator
# password on first start, creates the site with Helpdesk, and migrates it
# on later starts (after an image update). Everything lives in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/frappe/helpdesk:v16.4.0

USER root
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      mariadb-server redis-server supervisor openssl \
 && rm -rf /var/lib/apt/lists/* \
 && cp -a /home/frappe/frappe-bench/sites /opt/helpdesk-sites

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/helpdesk-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/helpdesk-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="frappe-helpdesk" \
      org.opencontainers.image.description="Frappe Helpdesk with MariaDB, Redis, workers, scheduler and nginx in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=600s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/api/method/ping || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
