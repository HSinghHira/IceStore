# syntax=docker/dockerfile:1.7
#
# tinyfeed turns a list of RSS, Atom and JSON feeds into one HTML page, but
# it only writes the file: upstream's docs pair it with a web server. This
# image puts upstream's tinyfeed binary (thebigroomxxl/tinyfeed) next to
# nginx: tinyfeed runs in daemon mode and rewrites the page on a timer, nginx
# serves it. The feed list lives in /data/feeds.txt.
#
# The daily bumper (update-upstream.yml) moves the tags below; the app's
# version follows tinyfeed's.

FROM thebigroomxxl/tinyfeed:v1.5.2 AS img-tinyfeed

FROM nginx:1.31.11-alpine

COPY --from=img-tinyfeed /usr/local/bin/tinyfeed /usr/local/bin/tinyfeed
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="tinyfeed" \
      org.opencontainers.image.description="tinyfeed in daemon mode with nginx serving the page" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
