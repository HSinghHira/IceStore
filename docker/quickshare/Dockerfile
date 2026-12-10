# syntax=docker/dockerfile:1.7
#
# Quickshare, as upstream ships it, plus one IceStore start script. Upstream
# reads the first admin from DEFAULTADMIN / DEFAULTADMINPWD and makes a new
# sign-in key on every start; here the password and TOKENSECRET are made
# once per install and kept outside the shared files folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM hexxa/quickshare:v0.11.4

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="quickshare" \
      org.opencontainers.image.description="Quickshare with a per-install admin password and sign-in key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8686
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/quickshare/start", "-c", "/quickshare/docker.yml"]
