# syntax=docker/dockerfile:1.7
#
# Uploady, as upstream ships it (serversideup php-fpm-apache with s6), plus:
# One change to upstream: the site address follows the browser's address
# unless UPLOADY_SITE_URL is set (config/config.php).
#
# Also:
#   - MariaDB from Debian's apt as one more s6 service, in place of the
#     mysql container in upstream's docker-compose.yml;
#   - one IceStore start script that makes the database and its password for
#     this install, keeps the uploads in /data,
#     then runs upstream's entrypoint.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/farisc0de/uploady:4.3.0

USER root
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends mariadb-server mariadb-client openssl util-linux; \
    rm -rf /var/lib/apt/lists/*; \
    mkdir -p /opt/uploady; \
    cp -a /var/www/html/uploads /opt/uploady/uploads; \
    f=/var/www/html/config/config.php; \
    grep -q 'define("SITE_URL", getenv("UPLOADY_SITE_URL") ?: "http://localhost/");' "$f"; \
    sed -i 's|define("SITE_URL", getenv("UPLOADY_SITE_URL") ?: "http://localhost/");|define("SITE_URL", (getenv("UPLOADY_SITE_URL") \&\& getenv("UPLOADY_SITE_URL") !== "auto") ? getenv("UPLOADY_SITE_URL") : (isset($_SERVER["HTTP_HOST"]) ? ((($_SERVER["HTTP_X_FORWARDED_PROTO"] ?? "") === "https" \|\| (!empty($_SERVER["HTTPS"]) \&\& $_SERVER["HTTPS"] !== "off")) ? "https" : "http") . "://" . $_SERVER["HTTP_HOST"] : "http://localhost:7481"));|' "$f"; \
    grep -q 'HTTP_HOST' "$f"

# MariaDB starts before php-fpm (and so before Apache).
COPY s6/mariadb /etc/s6-overlay/s6-rc.d/mariadb
RUN chmod +x /etc/s6-overlay/s6-rc.d/mariadb/run; \
    touch /etc/s6-overlay/user-bundles.d/user/contents.d/mariadb \
          /etc/s6-overlay/s6-rc.d/php-fpm/dependencies.d/mariadb

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV APACHE_DOCUMENT_ROOT=/var/www/html \
    SSL_MODE=off

LABEL org.opencontainers.image.title="uploady" \
      org.opencontainers.image.description="Uploady file sharing with MariaDB in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/init"]
