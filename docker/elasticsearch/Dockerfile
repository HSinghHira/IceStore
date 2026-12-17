# syntax=docker/dockerfile:1.7
#
# Elasticsearch, as upstream ships it (the official Docker Hub image), set
# up as one node for a home server, plus one IceStore start script that:
#   - gives every install its own password for the elastic user (made on
#     first start, kept in /icestore), shown in the CREDENTIALS box;
#   - gives the data folder ZimaOS makes (owned by root) to upstream's
#     elasticsearch user (1000:0), then starts upstream's entrypoint as it.
#
# Security stays on (sign-in with elastic and the password); HTTPS is off,
# since the port is reached on the home network (put a reverse proxy with
# TLS in front for anything else).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM elasticsearch:9.5.8

USER root
RUN set -eux; \
    { echo 'discovery.type: single-node'; \
      echo 'xpack.security.enabled: true'; \
      echo 'xpack.security.http.ssl.enabled: false'; \
      echo 'xpack.security.transport.ssl.enabled: false'; \
    } >> /usr/share/elasticsearch/config/elasticsearch.yml

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="elasticsearch" \
      org.opencontainers.image.description="Elasticsearch as one node with a per-install elastic password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 9200
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/bin/tini", "--", "/usr/local/bin/docker-entrypoint.sh", "eswrapper"]
