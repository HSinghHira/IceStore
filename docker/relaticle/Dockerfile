# syntax=docker/dockerfile:1.7
#
# Relaticle in one container: upstream's image (serversideup PHP with
# nginx and s6) plus
#   - Debian's PostgreSQL 17 (the major upstream's compose file uses) and
#     Redis, started before upstream's migrations and then run by s6;
#   - Horizon, the scheduler and Reverb, which upstream runs as three more
#     containers from the same image, as s6 longruns; Reverb's websocket
#     stays on the app's own origin under /reverb;
#   - one start script that makes APP_KEY and the database password on
#     first start, kept in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/relaticle/relaticle:3.25.3

USER root
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-17 postgresql-contrib redis-server openssl; \
    rm -rf /var/lib/apt/lists/*

COPY 45-icestore-db.sh /etc/entrypoint.d/45-icestore-db.sh
COPY reverb.conf /etc/nginx/server-opts.d/reverb.conf
COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN set -eux; \
    chmod +x /etc/entrypoint.d/45-icestore-db.sh; \
    for s in postgres redis horizon scheduler reverb; do \
      chmod +x /etc/s6-overlay/s6-rc.d/$s/run; \
      touch /etc/s6-overlay/user-bundles.d/user/contents.d/$s; \
    done; \
    touch /etc/s6-overlay/s6-rc.d/php-fpm/dependencies.d/postgres \
          /etc/s6-overlay/s6-rc.d/php-fpm/dependencies.d/redis

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# Listen on IPv4 only: nginx refuses to start on hosts without IPv6.
ENV NGINX_LISTEN_IP_PROTOCOL=ipv4

LABEL org.opencontainers.image.title="relaticle" \
      org.opencontainers.image.description="Relaticle CRM with PostgreSQL, Redis, Horizon, the scheduler and Reverb in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/up || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/init"]
