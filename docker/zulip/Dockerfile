# syntax=docker/dockerfile:1.7
#
# Zulip in one container: upstream's zulip-server image (Django, Tornado,
# nginx and the queue workers under supervisord) plus the four services
# its compose file runs beside it, installed from Ubuntu: PostgreSQL 16
# (with the hunspell dictionary and stop words Zulip's full-text search
# uses, as upstream's zulip-postgresql image adds), RabbitMQ, Redis and
# memcached. They run under the same supervisord. Everything lives in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/zulip/zulip-server:11.5-2

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      postgresql-16 hunspell-en-us rabbitmq-server redis-server memcached sasl2-bin \
 && rm -rf /var/lib/apt/lists/* \
 && TS=/usr/share/postgresql/16/tsearch_data \
 && ln -sf /usr/share/hunspell/en_US.dic "$TS/en_us.dict" \
 && ln -sf /usr/share/hunspell/en_US.aff "$TS/en_us.affix" \
 && cp /home/zulip/deployments/current/puppet/zulip/files/postgresql/zulip_english.stop "$TS/zulip_english.stop" \
 && mkdir -p /usr/local/sbin

# Zulip always marks its cookies Secure (and names them __Host-), so
# browsers drop them over plain http and nobody can sign in on the LAN.
# Keep that for https, and leave it off when EXTERNAL_URI_SCHEME is http
# (the start script sets it from PUBLIC_URL).
RUN f=/home/zulip/deployments/current/zproject/computed_settings.py \
 && grep -q '^# Turn it off for local testing because we don.t have SSL.$' "$f" \
 && sed -i '/^# Turn it off for local testing because we don.t have SSL.$/{n;s/^if PRODUCTION:$/if PRODUCTION and EXTERNAL_URI_SCHEME == "https:\/\/":/}' "$f" \
 && grep -q '^if PRODUCTION and EXTERNAL_URI_SCHEME == "https://":$' "$f"

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/zulip-svc
COPY supervisord-shim.sh /usr/local/sbin/supervisord
COPY services.conf /etc/supervisor/conf.d/icestore-services.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/zulip-svc /usr/local/sbin/supervisord /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="zulip" \
      org.opencontainers.image.description="Zulip with PostgreSQL, RabbitMQ, Redis and memcached in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=600s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["app:run"]
