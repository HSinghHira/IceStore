# syntax=docker/dockerfile:1.7
#
# Aria2 with AriaNg, as upstream ships it, plus one IceStore start script that gives
# every install its own login (made on first start, kept in the data folder)
# and prints it in a CREDENTIALS box. Then upstream's own start runs.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM hurlenko/aria2-ariang:1.3.15

# start.sh appends the login to the Caddyfile on every start; keep a clean
# copy so a restart does not add it twice.
RUN cp /usr/local/caddy/Caddyfile /usr/local/caddy/Caddyfile.icestore

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="aria2-ariang" \
      org.opencontainers.image.description="Aria2 with AriaNg with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["--conf-path=/aria2/conf/aria2.conf"]
