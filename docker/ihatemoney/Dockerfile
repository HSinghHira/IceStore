# syntax=docker/dockerfile:1.7
#
# I Hate Money, as upstream ships it, plus one IceStore start script that
# gives every install its own SECRET_KEY (upstream's image ships "tralala"
# for everyone), kept in /database.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ihatemoney/ihatemoney:7.2.1

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="ihatemoney" \
      org.opencontainers.image.description="I Hate Money with a per-install secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/src/conf/entrypoint.sh"]
