# syntax=docker/dockerfile:1.7
#
# diskover, as linuxserver.io ships it, with Elasticsearch inside the
# container, so it is one app with one folder:
#   - Elasticsearch 7.17 (the version linuxserver.io's example uses) comes
#     from the official image, without its glibc JDK, and runs on Alpine's
#     OpenJDK 17 as the s6 service svc-elasticsearch on 127.0.0.1:9200.
#   - the start script points diskover at it and prints the first login.
#
# The daily bumper (update-upstream.yml) moves the tags below.

# auto-update: keep-minor
FROM elasticsearch:7.17.28 AS img-elasticsearch

FROM lscr.io/linuxserver/diskover:v2.3.5-ls259

RUN apk add --no-cache openjdk17-jre-headless openssl
COPY --from=img-elasticsearch /usr/share/elasticsearch /opt/elasticsearch
RUN rm -rf /opt/elasticsearch/jdk /opt/elasticsearch/modules/x-pack-ml/platform \
 && test -x /usr/lib/jvm/java-17-openjdk/bin/java

COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN chmod +x /etc/s6-overlay/s6-rc.d/svc-elasticsearch/run \
 && touch /etc/s6-overlay/s6-rc.d/user/contents.d/svc-elasticsearch

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="diskover" \
      org.opencontainers.image.description="diskover with Elasticsearch inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
