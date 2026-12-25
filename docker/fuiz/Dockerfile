# syntax=docker/dockerfile:1.7
#
# Fuiz in one container. Upstream's self-hosted setup runs four containers:
# the SvelteKit website, the game server, the image server (corkboard) and
# Caddy in front. Here the website image (Alpine, Bun) is the base, the two
# Rust servers are copied from their own images (Debian) with the glibc they
# link to, which they load through its own loader (/opt/glibc), and nginx
# takes Caddy's place on port 8080 with the same routes:
#   /api/*        -> game server (WebSockets too), prefix stripped
#   /corkboard/*  -> image server, prefix stripped
#   everything else -> website
# supervisord starts them all.
#
# Upstream tags its images with short commit hashes, which the daily bumper
# can't follow, so they are held. To update, set the tags `latest` points at
# (website and game-backend are tagged separately), bump docker/fuiz/VERSION
# and x-casaos.version, and rebuild.

# auto-update: hold
FROM registry.gitlab.com/fuiz/game-backend/fuiz-server:d6828565 AS img-gameserver
# auto-update: hold
FROM registry.gitlab.com/fuiz/game-backend/corkboard-server:d6828565 AS img-corkboard
# auto-update: hold
FROM registry.gitlab.com/fuiz/website:a1676b4c

RUN apk add --no-cache bash nginx supervisor curl tzdata

COPY --from=img-gameserver /usr/lib/x86_64-linux-gnu/ /opt/glibc/
COPY --from=img-gameserver /usr/local/bin/fuiz-server /opt/fuiz/fuiz-server
COPY --from=img-corkboard /usr/local/bin/corkboard-server /opt/fuiz/corkboard-server
RUN /opt/glibc/ld-linux-x86-64.so.2 --library-path /opt/glibc --list /opt/fuiz/fuiz-server \
 && /opt/glibc/ld-linux-x86-64.so.2 --library-path /opt/glibc --list /opt/fuiz/corkboard-server

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/fuiz-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY nginx.conf.tpl /etc/nginx/icestore.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/fuiz-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="fuiz" \
      org.opencontainers.image.description="Fuiz (website, game server and image server) in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
