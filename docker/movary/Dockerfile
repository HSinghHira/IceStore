# syntax=docker/dockerfile:1.7
#
# Movary, as upstream ships it (nginx, PHP-FPM and the job worker, SQLite
# by default), without nginx's IPv6 listen line, plus one IceStore start
# script that makes APPLICATION_SECRET on first start, keeps it in the
# storage folder and hands that folder to Movary's user before upstream's
# entrypoint runs.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM leepeuker/movary:0.84

USER root
# BusyBox's setpriv cannot change users; util-linux's can.
RUN apk add --no-cache setpriv
# nginx stops at start on hosts with IPv6 turned off ("[::]:8080 failed");
# IPv4 is enough inside the container.
RUN f=/etc/nginx/conf.d/default.conf; \
    grep -q 'listen \[::\]:8080' "$f" && sed -i '/listen \[::\]:8080/d' "$f"
COPY icestore-start.sh /usr/local/bin/icestore-start
RUN chmod +x /usr/local/bin/icestore-start

LABEL org.opencontainers.image.title="movary" \
      org.opencontainers.image.description="Movary with a per-install application secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV DATABASE_MODE=sqlite
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD curl --silent --fail http://127.0.0.1:8080/fpm-ping || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
