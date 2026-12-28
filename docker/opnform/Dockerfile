# syntax=docker/dockerfile:1.7
#
# OpnForm in one container: upstream's API image (Laravel on php-fpm,
# Alpine) plus
#   - the Nuxt web client and its node binary, copied from upstream's client
#     image (same Alpine release);
#   - nginx with upstream's ingress rules, PostgreSQL 18, Redis and
#     supervisord, for the six containers upstream's compose file runs;
#   - one start script that makes APP_KEY, JWT_SECRET, the client's API
#     secret and the database password on first start, kept in /data.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM jhumanj/opnform-client:2.10.0 AS img-client

FROM jhumanj/opnform-api:2.10.0

USER root
RUN apk add --no-cache nginx postgresql18 postgresql18-contrib postgresql18-client redis supervisor setpriv openssl tzdata libstdc++ libgcc

COPY --from=img-client /usr/local/bin/node /usr/local/bin/node
COPY --from=img-client /app /opt/opnform-client
RUN node -v

COPY nginx.conf /etc/nginx/http.d/default.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/opnform-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/opnform-svc /usr/local/lib/icestore/credentials.sh \
 && cp -a /usr/share/nginx/html/storage /opt/opnform-storage

LABEL org.opencontainers.image.title="opnform" \
      org.opencontainers.image.description="OpnForm API, web client, PostgreSQL and Redis in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=240s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/login || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
