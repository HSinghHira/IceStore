# syntax=docker/dockerfile:1.7
#
# InvoiceShelf, as upstream ships it (serversideup/php: nginx, PHP-FPM and
# the Laravel scheduler under s6), plus a start script for ZimaOS's bind
# folder: upstream's storage/ holds the PDF templates and is meant to be a
# named volume (which Docker fills from the image). A bind folder starts
# empty and root-owned, so the script copies the image's storage/ in, hands
# it to www-data (82), and sets defaults for SQLite and sign-in by IP
# address. InvoiceShelf makes its own APP_KEY and keeps it in storage/.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM invoiceshelf/invoiceshelf:2.4.9

USER root
RUN cp -a /var/www/html/storage /opt/invoiceshelf-storage.dist
COPY icestore-start.sh /usr/local/bin/icestore-start
RUN chmod +x /usr/local/bin/icestore-start

# serversideup's nginx also listens on [::], which fails where IPv6 is off.
ENV NGINX_LISTEN_IP_PROTOCOL=ipv4

LABEL org.opencontainers.image.title="invoiceshelf" \
      org.opencontainers.image.description="InvoiceShelf with SQLite on a ZimaOS data folder" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["/init"]
