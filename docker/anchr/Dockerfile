# syntax=docker/dockerfile:1.7
#
# Anchr, built from its release (upstream publishes no image), plus one
# IceStore start script that makes the token-signing secret for this install.
# MongoDB runs as a second container in the IceStore compose file.
#
# The daily bumper (update-upstream.yml) moves the Node tag below.

# auto-update: keep-major
FROM node:24.24.0-alpine3.25

ARG ANCHR_VERSION=3.7.3
WORKDIR /app
RUN apk add --no-cache bash git openssh-client openssl curl setpriv \
 && git config --global url."https://github.com/".insteadOf git://github.com/ \
 && curl -fsSL "https://codeload.github.com/muety/anchr/tar.gz/refs/tags/${ANCHR_VERSION}" | tar xz --strip-components=1 \
 && npm install -g bower \
 && npm install \
 && cd public && bower install --allow-root && cd .. \
 && npm run build \
 && npm uninstall -g bower \
 && npm cache clean --force \
 && rm -rf /root/.cache /root/.npm /tmp/* public/bower_components/*/test \
 && mkdir -p /app/data/uploads /var/log/anchr \
 && chown -R node:node /app/data /var/log/anchr

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="anchr" \
      org.opencontainers.image.description="Anchr built from its release, with a per-install secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV NODE_ENV=production LISTEN_ADDR=0.0.0.0 PORT=3000 ANCHR_UPLOAD_DIR=/app/data/uploads
EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "app.js"]
