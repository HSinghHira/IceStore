# syntax=docker/dockerfile:1.7
#
# Operational, as upstream ships it, plus:
#   - MariaDB under supervisord, so the database upstream runs as a second
#     container lives in the same one;
#   - the API under /api on the web port, so the app needs one port;
#   - one IceStore start script that makes the database password, the
#     session secret and the push keys for this install (kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/operational-co/operational.co:0.4.0

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata supervisor mariadb-server mariadb-client && rm -rf /var/lib/apt/lists/*
RUN cp /var/www/html/index.html /var/www/html/index.html.orig \
 && sed -i 's#^  location / {#  location /api/v1/ {\n    proxy_pass http://127.0.0.1:2000;\n    proxy_set_header Host $host;\n    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;\n    client_max_body_size 20m;\n  }\n\n  location /api/ {\n    proxy_pass http://127.0.0.1:2000/;\n    proxy_http_version 1.1;\n    proxy_set_header Upgrade $http_upgrade;\n    proxy_set_header Connection "upgrade";\n    proxy_set_header Host $host;\n    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;\n    client_max_body_size 20m;\n  }\n\n  location / {#' /etc/nginx/conf.d/default.conf \
 && grep -q 'location /api/v1/' /etc/nginx/conf.d/default.conf \
 && rm -rf /monorepo/backend/public/uploads && ln -s /icestore/uploads /monorepo/backend/public/uploads

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/operational-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/operational-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="operational" \
      org.opencontainers.image.description="Operational with MariaDB inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
