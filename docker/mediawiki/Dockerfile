# syntax=docker/dockerfile:1.7
#
# MediaWiki, as the official image ships it, plus one start script that
# installs the wiki on first start, so there is no web installer and no
# LocalSettings.php to download and copy back:
#   - SQLite database, LocalSettings.php and uploads all live in /data;
#   - the admin password is made on first start and shown in the log;
#   - the wiki follows the address you open it on ($wgServer is detected
#     from each request), so it works by IP or by name;
#   - on every later start, maintenance/update runs (needed after the
#     daily bumper moves MediaWiki to a newer version).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM mediawiki:1.47.1

COPY icestore-start.sh /usr/local/bin/icestore-start
RUN set -eux; \
    chmod +x /usr/local/bin/icestore-start; \
    mv /var/www/html/images /var/www/images.dist; \
    ln -s /data/images /var/www/html/images; \
    ln -s /data/LocalSettings.php /var/www/html/LocalSettings.php

LABEL org.opencontainers.image.title="mediawiki" \
      org.opencontainers.image.description="MediaWiki installed on first start with SQLite and a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/index.php || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["apache2-foreground"]
