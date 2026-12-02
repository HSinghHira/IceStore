# syntax=docker/dockerfile:1.7
#
# ownCloud Server, as upstream ships it, plus one IceStore start script that
# gives every install its own admin password (upstream's default is
# admin/admin) and trusts the address in OWNCLOUD_DOMAIN. The password is made
# on first start and kept in /mnt/data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM owncloud/server:11.1.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="owncloud" \
      org.opencontainers.image.description="ownCloud Server with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/owncloud", "server"]
