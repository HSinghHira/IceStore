# syntax=docker/dockerfile:1.7
#
# FOSSBilling, as upstream ships it (php apache with cron), plus:
#   - MariaDB from Debian's apt and supervisord, so the database lives in the
#     same container;
#   - one IceStore start script that makes the database and its password for
#     this install and keeps config.php and the data folder in /data.
#
# One change to upstream: the web installer's database fields come filled in
# (install.php already does this for DDEV; here it reads ICESTORE_DB_*).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM fossbilling/fossbilling:0.8.9

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends mariadb-server mariadb-client supervisor openssl util-linux; \
    rm -rf /var/lib/apt/lists/*; \
    f=/var/www/html/install/install.php; \
    grep -q "getenv('IS_DDEV') === 'true' && \$action === 'index'" "$f"; \
    sed -i "s|getenv('IS_DDEV') === 'true' && \$action === 'index'|getenv('ICESTORE_DB_PASSWORD') \&\& \$action === 'index'|" "$f"; \
    sed -i "s|set('database_hostname', 'db')|set('database_hostname', '127.0.0.1')|; s|set('database_name', 'db')|set('database_name', 'fossbilling')|; s|set('database_username', 'db')|set('database_username', 'fossbilling')|; s|set('database_password', 'db')|set('database_password', getenv('ICESTORE_DB_PASSWORD'))|" "$f"; \
    grep -q "getenv('ICESTORE_DB_PASSWORD'))" "$f"; \
    cp -a /var/www/html/data /opt/fossbilling-data

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY keep-config.sh /usr/local/bin/fossbilling-keep-config
COPY supervisord.conf /etc/supervisor/fossbilling.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/fossbilling-keep-config /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="fossbilling" \
      org.opencontainers.image.description="FOSSBilling with MariaDB in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /var/www/html
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
