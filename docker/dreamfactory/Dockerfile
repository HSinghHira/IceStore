# syntax=docker/dockerfile:1.7
#
# DreamFactory, as upstream's df-docker image ships it (nginx, PHP-FPM and
# a SQLite system database). IceStore adds one start script: it makes the
# Laravel APP_KEY and the first admin's password on first start and keeps
# them in the storage folder, so they survive updates and re-creates.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM dreamfactorysoftware/df-docker:7.8.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="dreamfactory" \
      org.opencontainers.image.description="DreamFactory API generator with a per-install app key and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/docker-entrypoint.sh"]
