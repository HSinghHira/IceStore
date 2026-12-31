# syntax=docker/dockerfile:1.7
#
# Surmai, as upstream ships it, plus one IceStore start script that gives
# every install its own admin password (made on first start, kept in the
# data folder) instead of a fixed one in the compose file.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/rohitkumbhar/surmai:v0.10.1

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="surmai" \
      org.opencontainers.image.description="Surmai travel organiser with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PB_DATA_DIRECTORY=/pb_data

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/pb/litestream-init.sh"]
