# syntax=docker/dockerfile:1.7
#
# Directus, as upstream ships it, plus one IceStore start script that:
#   - gives every install its own KEY, SECRET and first admin password (made
#     on first start, kept in /directus/database);
#   - uses SQLite in /directus/database unless you set another database;
#   - hands the data folders to the node user, then runs Directus as node.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM directus/directus:12.7.0

USER root
RUN apk add --no-cache su-exec

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="directus" \
      org.opencontainers.image.description="Directus with per-install secrets and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "docker-entrypoint.cjs"]
