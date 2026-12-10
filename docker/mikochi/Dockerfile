# syntax=docker/dockerfile:1.7
#
# Mikochi, as upstream ships it, plus one IceStore start script. Upstream's
# default login is root / pass and its sign-in key changes on every start;
# here both the password and JWT_SECRET are made for each install and kept.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM zer0tonin/mikochi:1.14.1

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mikochi" \
      org.opencontainers.image.description="Mikochi with a per-install password and sign-in key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["mikochi"]
