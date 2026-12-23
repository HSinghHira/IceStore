# syntax=docker/dockerfile:1.7
#
# Dreeve (formerly Statistics for Strava) in one container. Upstream runs the
# same image twice, as the web app and as a background daemon, sharing one
# SQLite database. Here supervisord runs both, and the IceStore start script
# makes the APP_SECRET and the admin password on the first start (upstream
# needs both set by hand before it starts).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM robiningelbrecht/dreeve:v5.9.7

RUN apk add --no-cache supervisor
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/icestore/supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="dreeve" \
      org.opencontainers.image.description="Dreeve web app and daemon in one container, with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=5s --start-period=90s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:2019/metrics || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-c", "/etc/icestore/supervisord.conf"]
