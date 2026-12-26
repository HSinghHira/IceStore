# syntax=docker/dockerfile:1.7
#
# phpList in one container: upstream's phplist/phplist image (Apache, PHP,
# cron, Debian 12) plus MariaDB from Debian, for the database container
# upstream's compose file adds. One start script makes the database
# password, the phpList secret and the admin password on first start and
# starts MariaDB before upstream's entrypoint, which waits for it, sets up
# the tables and the admin, and starts Apache. Everything lives in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM phplist/phplist:3.7.0

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends mariadb-server openssl curl \
 && rm -rf /var/lib/apt/lists/* \
 && cp -a /var/www/phpList3/public_html/images /opt/phplist-images

# Upstream's config.php keeps "define" lines that config-icestore.php may
# set first, so it goes in front of them; the include of the extra file
# comes last.
COPY config-icestore.php /tmp/config-icestore.php
RUN grep -q "define('PHPMAILER_SECURE',0);" /etc/phplist/config.php \
 && sed -i "s/^define('PHPMAILER_SECURE',0);/if (!defined('PHPMAILER_SECURE')) { define('PHPMAILER_SECURE',0); }/" /etc/phplist/config.php \
 && awk 'FNR==NR{a=a $0 "\n"; next} /^\$mailhost = getenv/ && !d {printf "%s", a; d=1} {print}' /tmp/config-icestore.php /etc/phplist/config.php > /tmp/config.php \
 && grep -q "added by IceStore" /tmp/config.php && mv /tmp/config.php /etc/phplist/config.php && rm /tmp/config-icestore.php

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="phplist" \
      org.opencontainers.image.description="phpList newsletter manager with MariaDB in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1/lists/admin/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/docker-entrypoint.sh"]
