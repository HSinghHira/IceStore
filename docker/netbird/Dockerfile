# syntax=docker/dockerfile:1.7
#
# NetBird in one container: the combined netbird-server (management, signal,
# relay, STUN and the built-in sign-in server) plus the web dashboard, behind
# one nginx on port 8080, the way upstream's getting-started.sh wires them
# with Traefik. IceStore's start script writes config.yaml from PUBLIC_URL
# and gives every install its own relay secret, cookie key and database
# encryption key (made on first start, kept in /var/lib/netbird).
#
# The daily bumper (update-upstream.yml) moves the two tags below.

FROM netbirdio/dashboard:v2.104.0 AS img-dashboard

FROM netbirdio/netbird-server:0.86.1

# nginx comes from nginx.org (stable), not Ubuntu: Ubuntu 24.04's 1.24 can't
# serve HTTP/1.1 and cleartext HTTP/2 (gRPC) on one port, and NetBird's
# clients, relay and dashboard all share port 8080.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg openssl supervisor gettext-base; \
    . /etc/os-release; \
    curl -fsSL https://nginx.org/keys/nginx_signing.key | gpg --dearmor -o /usr/share/keyrings/nginx.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/nginx.gpg] http://nginx.org/packages/ubuntu ${VERSION_CODENAME} nginx" > /etc/apt/sources.list.d/nginx.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends nginx; \
    apt-get purge -y gnupg; apt-get autoremove -y; \
    rm -rf /var/lib/apt/lists/* /etc/nginx/conf.d/*

# The dashboard's static files and its own start script. The start script
# fills the addresses into the files, so the start script copies a pristine
# copy into place on every start (a changed PUBLIC_URL then takes effect).
COPY --from=img-dashboard /usr/share/nginx/html /opt/netbird/dashboard.dist
COPY --from=img-dashboard /usr/local/init_react_envs.sh /opt/netbird/init_react_envs.sh

COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY nginx.conf /etc/nginx/nginx.conf
COPY gateway.conf.tpl https-note.html /opt/netbird/
COPY supervisord.conf /etc/supervisor/supervisord.conf
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh /opt/netbird/init_react_envs.sh; \
    mkdir -p /etc/nginx/http.d /etc/netbird /var/lib/netbird

LABEL org.opencontainers.image.title="netbird" \
      org.opencontainers.image.description="NetBird server and dashboard in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/supervisord.conf"]
