# syntax=docker/dockerfile:1.7
#
# StackStorm as one container. Upstream's st2-docker runs 14 containers from
# the same base image; here they are processes under supervisord:
#   - every st2 service (api, auth, stream, action runner, scheduler,
#     workflow engine, rules engine, sensors, timers, notifier, garbage
#     collector) from upstream's st2actionrunner image (the st2 base plus
#     the action runner's extras);
#   - the web UI and its nginx config, copied from upstream's st2web image;
#   - MongoDB, copied from the official image built on the same Ubuntu;
#   - RabbitMQ and Redis from Ubuntu's packages;
#   - one IceStore start script that makes the st2admin password, the
#     datastore encryption key and the stanley SSH key for this install.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM stackstorm/st2web:3.9.0 AS img-web
FROM mongo:7.0.50-jammy AS img-mongo
FROM stackstorm/st2actionrunner:3.9.0

USER root
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      nginx gettext-base rabbitmq-server redis-server supervisor openssl curl ca-certificates openssh-client tzdata \
 && rm -f /etc/nginx/sites-enabled/default \
 && rm -rf /var/lib/apt/lists/*
COPY --from=img-mongo /usr/bin/mongod /usr/bin/mongosh /usr/bin/
COPY --from=img-web /opt/stackstorm/static/webui /opt/stackstorm/static/webui
COPY --from=img-web /etc/nginx/conf.d/st2-http.template /etc/nginx/st2-http.template
# The services talk over 127.0.0.1 here.
RUN ST2_AUTH_URL=http://127.0.0.1:9100/ ST2_API_URL=http://127.0.0.1:9101/ ST2_STREAM_URL=http://127.0.0.1:9102/ \
      envsubst '${ST2_AUTH_URL} ${ST2_API_URL} ${ST2_STREAM_URL}' < /etc/nginx/st2-http.template > /etc/nginx/conf.d/st2.conf \
 && sed -i 's#^\s*add_header\s*Strict-Transport-Security.*##' /etc/nginx/conf.d/st2.conf \
 && nginx -t \
 && cp -a /opt/stackstorm/packs /opt/stackstorm/packs.dist

COPY st2.docker.conf /etc/st2/st2.docker.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/st2-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/st2-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="stackstorm" \
      org.opencontainers.image.description="StackStorm with every service, MongoDB, RabbitMQ and Redis in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
