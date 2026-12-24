# syntax=docker/dockerfile:1.7
#
# Samba (dockur/samba) for IceStore, as upstream ships it, plus one start
# script that replaces upstream's shared default password ("secret") with
# one made for this install, kept in /config, and shows it in a CREDENTIALS
# box. Everything else is upstream's samba.sh.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM dockurr/samba:4.23.10

RUN apk add --no-cache openssl
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# Blank means "use the password made for this install".
ENV PASS=""

LABEL org.opencontainers.image.title="samba" \
      org.opencontainers.image.description="dockur/samba with a per-install password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/icestore-init"]
CMD ["/usr/bin/samba.sh"]
