# syntax=docker/dockerfile:1.7
#
# Microweber, as upstream ships it, plus one IceStore start script. The site's
# code, its config (written by the web installer, with the app key) and the
# uploaded media all live in /var/www/html, so the image keeps a pristine copy
# of that folder and the script copies it into the empty data folder on the
# first start. Later starts use the folder as it is, so the site survives
# restarts and updates of the container.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM microweber/microweber:v2.0.19

USER 0:0
RUN cp -a /var/www/html /usr/src/microweber
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="microweber" \
      org.opencontainers.image.description="Microweber with its site folder kept in the data folder" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["apache2-foreground"]
