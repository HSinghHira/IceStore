# syntax=docker/dockerfile:1.7
#
# RustFS, as upstream ships it, plus one IceStore start script that gives
# every install its own login (made on first start, kept in the data folder)
# and prints it in a CREDENTIALS box. Then upstream's own start runs.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM rustfs/rustfs:1.1.0

# The start script runs as root to set up the folders, then runs upstream's
# entrypoint as the image's rustfs user (10001). The console is on 9001.
USER root
# BusyBox setpriv has no --reuid; the util-linux one does.
RUN apk add --no-cache setpriv
ENV RUSTFS_CONSOLE_ENABLE=true

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="rustfs" \
      org.opencontainers.image.description="RustFS with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["rustfs"]
