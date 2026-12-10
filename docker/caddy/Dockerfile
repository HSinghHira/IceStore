# syntax=docker/dockerfile:1.7
#
# Caddy, as upstream ships it, plus one IceStore start script. ZimaOS mounts
# an empty folder over /etc/caddy, which would hide upstream's Caddyfile and
# stop Caddy from starting, so the script writes a starter Caddyfile (and a
# welcome page in /srv) on first start. Nothing is overwritten after that.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM caddy:2.11.9

RUN cp /etc/caddy/Caddyfile /usr/share/caddy/Caddyfile.upstream
COPY Caddyfile.starter /usr/share/caddy/Caddyfile.starter
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="caddy" \
      org.opencontainers.image.description="Caddy with a starter Caddyfile for an empty config folder" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["caddy", "run", "--config", "/etc/caddy/Caddyfile", "--adapter", "caddyfile"]
