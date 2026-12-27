# syntax=docker/dockerfile:1.7
#
# doccano, as upstream ships it, plus one IceStore start script that gives
# every install its own login (made on first start, kept in the data folder)
# and prints it in a CREDENTIALS box. Then upstream's own start runs.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM doccano/doccano:1.8.5

# The start script runs as root to set up /data, then runs upstream's
# run.sh as the image's doccano user.
USER root

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="doccano" \
      org.opencontainers.image.description="doccano with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/doccano/tools/run.sh"]
