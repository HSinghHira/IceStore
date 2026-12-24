# syntax=docker/dockerfile:1.7
#
# SeaweedFS, as upstream ships it (Alpine, `weed mini`: master, volume,
# filer, S3, WebDAV and the Admin UI in one process), plus one IceStore start
# script that gives every install its own S3 keys and Admin UI password
# (made on the first start, kept in /data) and shows them in a CREDENTIALS
# box. Upstream's own entrypoint still runs after it.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM chrislusf/seaweedfs:4.59

RUN apk add --no-cache openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="seaweedfs" \
      org.opencontainers.image.description="SeaweedFS weed mini with per-install S3 keys and Admin UI password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["mini", "-dir=/data"]
