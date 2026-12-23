# syntax=docker/dockerfile:1.7
#
# Apache Solr, as upstream ships it, plus one IceStore start script. Upstream
# runs as user 8983 and stops with "Cannot write to /var/solr" on the
# root-owned folder ZimaOS makes, and Solr refuses to run as root. The script
# starts as root, gives /var/solr to the solr user and then runs upstream's
# entrypoint as that user.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM solr:10.1.0

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="solr" \
      org.opencontainers.image.description="Apache Solr that works on a root-owned data folder" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["solr-foreground"]
