# syntax=docker/dockerfile:1.7
#
# Bichon, as upstream ships it, plus one IceStore start script. Upstream
# encrypts saved mail passwords with BICHON_ENCRYPT_PASSWORD, which its
# example sets to a shared word; here it is made for each install and kept
# in the data folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM rustmailer/bichon:2.4.10

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="bichon" \
      org.opencontainers.image.description="Bichon with a per-install encryption password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials \
    BICHON_ROOT_DIR=/data
EXPOSE 15630
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/icestore-init"]
CMD ["/opt/bichon/bichon-server"]
