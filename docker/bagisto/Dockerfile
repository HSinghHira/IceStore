# syntax=docker/dockerfile:1.7
#
# Bagisto, as upstream's webkul/bagisto image ships it: nginx, PHP-FPM,
# MySQL, the queue worker, Reverb and cron under supervisord, with the
# store already installed in the image's database. IceStore adds one
# start script that keeps the database, the storage folder and .env in
# /data, and on first start replaces what the image shares with every
# install (the Laravel APP_KEY, the database passwords and the admin's
# admin123 password) with values made for this install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM webkul/bagisto:2.5.3

# The image's installed database, storage folder and .env become seeds
# that the start script copies into /data on first start. .env is copied
# back in on every start (upstream's entrypoint edits it with sed -i,
# which would replace a link with a plain file).
RUN mkdir -p /opt/icestore \
 && mv /var/lib/mysql /opt/icestore/mysql \
 && ln -s /data/mysql /var/lib/mysql \
 && mv /var/www/bagisto/storage /opt/icestore/storage \
 && ln -s /data/storage /var/www/bagisto/storage \
 && cp /var/www/bagisto/.env /opt/icestore/env \
 && sed -i '/listen \[::\]:80/d' /etc/nginx/conf.d/bagisto.conf

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="bagisto" \
      org.opencontainers.image.description="Bagisto online shop with its bundled MySQL, data in /data and per-install keys and passwords" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/supervisord", "-n", "-c", "/etc/supervisor/supervisord.conf"]
