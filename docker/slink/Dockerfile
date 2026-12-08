# syntax=docker/dockerfile:1.7
#
# Slink, as upstream ships it, plus one IceStore start script:
#
#   - The first admin gets a password made for this install (upstream creates
#     the admin from ADMIN_EMAIL/ADMIN_PASSWORD once, and skips it when the
#     account exists). The password is shown in the CREDENTIALS banner.
#   - Upstream's image sets ORIGIN=http://localhost:3000, which makes form
#     posts from any other address fail. Unless a real address is set, the
#     script blanks it, so Slink follows the address the browser used.
#
# Then upstream's own entrypoint runs (secrets, ownership, s6 /init).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM anirdev/slink:v1.14.7

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# s6-overlay may mount a fresh /run; keep the banner file in /tmp.
ENV AIO_CRED_FILE=/tmp/icestore-credentials

LABEL org.opencontainers.image.title="slink" \
      org.opencontainers.image.description="Slink with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
