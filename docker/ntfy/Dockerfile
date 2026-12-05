# syntax=docker/dockerfile:1.7
#
# ntfy, as upstream ships it, plus one IceStore start script that locks the
# server down by default and makes an admin password once per install (kept
# in /var/lib/ntfy/password.txt, shown in the CREDENTIALS banner). This used
# to be an inline shell script in the compose file, which ZimaOS broke by
# replacing `$` twice.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM binwiederhier/ntfy:v2.32.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ntfy" \
      org.opencontainers.image.description="ntfy, locked down, with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["serve"]
