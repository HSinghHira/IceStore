# syntax=docker/dockerfile:1.7
#
# TiddlyWiki on Node.js (nicolaw/tiddlywiki), as upstream ships it, plus one
# IceStore start script. Upstream serves the wiki with no sign-in unless
# TW_PASSWORD is set; here a password is made for each install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM nicolaw/tiddlywiki:5.3.6
USER root
RUN if command -v apk >/dev/null; then apk add --no-cache setpriv; \
    else apt-get update && apt-get install -y --no-install-recommends util-linux && rm -rf /var/lib/apt/lists/*; fi \
 && command -v setpriv >/dev/null

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="tiddlywiki" \
      org.opencontainers.image.description="TiddlyWiki on Node.js with a per-install password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
WORKDIR /var/lib/tiddlywiki
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/bin/sh", "/usr/local/bin/init-and-run"]
