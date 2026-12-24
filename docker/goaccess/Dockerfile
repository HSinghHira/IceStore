# syntax=docker/dockerfile:1.7
#
# GoAccess, as upstream ships it (Alpine), plus BusyBox's small web server
# and one IceStore start script, so the live HTML report works on its own:
#   - the report page is served on 8080 (published as 7503);
#   - GoAccess's WebSocket server runs on 7504 inside and out, the port the
#     report page connects back to on the same host;
#   - parsed data is kept in /data/db, so history survives restarts.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM allinurl/goaccess:1.13.1

RUN apk add --no-cache busybox-extras

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="goaccess" \
      org.opencontainers.image.description="GoAccess live HTML report with a built-in web server" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080 7504
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
