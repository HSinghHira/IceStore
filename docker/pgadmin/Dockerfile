# syntax=docker/dockerfile:1.7
#
# pgAdmin 4, as upstream ships it, plus one IceStore start script that makes
# a per-install login on first start (kept in the data folder), hands it to
# pgAdmin as PGADMIN_DEFAULT_EMAIL / PGADMIN_DEFAULT_PASSWORD and prints it in
# a CREDENTIALS box. Then upstream's /entrypoint.sh runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM dpage/pgadmin4:9.20

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="pgadmin" \
      org.opencontainers.image.description="pgAdmin 4 with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
