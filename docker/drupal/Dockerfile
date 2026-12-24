# syntax=docker/dockerfile:1.7
#
# Drupal (official image, Apache), plus one IceStore start script. Fresh
# bind folders for sites, modules, themes and profiles are empty and owned
# by root, so the script copies the image's own files into them on the
# first start and gives them to www-data, then runs upstream's command.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM drupal:12.0.1

USER root
RUN mkdir -p /opt/drupal-defaults && cp -a /opt/drupal/web/sites /opt/drupal/web/modules /opt/drupal/web/themes /opt/drupal/web/profiles /opt/drupal-defaults/
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="drupal" \
      org.opencontainers.image.description="Drupal with empty bind folders filled from the image on start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
