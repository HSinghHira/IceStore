# syntax=docker/dockerfile:1.7
#
# Grist, as upstream ships it, plus one IceStore start script that makes the
# session secret (upstream falls back to one fixed string for everyone) and
# the admin-panel boot key for each install, kept in /persist/icestore.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM gristlabs/grist:1.7.23

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="grist" \
      org.opencontainers.image.description="Grist with a per-install session secret and boot key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8484
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["./sandbox/docker_entrypoint.sh", "./sandbox/run.sh"]
