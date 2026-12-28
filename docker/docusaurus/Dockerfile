# syntax=docker/dockerfile:1.7
#
# Docusaurus publishes no image: it is a site generator you run with Node.
# This image holds a ready starter site (upstream's "classic" template made
# with create-docusaurus, dependencies installed) and one IceStore start
# script that copies it into the empty data folder on the first start and
# then runs the Docusaurus server on it, so you edit the Markdown in the data
# folder and the page updates by itself.
#
# The daily bumper (update-upstream.yml) moves the Node 22 tag below; the
# Docusaurus release is the ARG.

# auto-update: keep-major
FROM node:22.24.0-alpine3.25

ARG DOCUSAURUS_VERSION=3.10.2
RUN npx --yes "create-docusaurus@${DOCUSAURUS_VERSION}" /usr/src/site classic --javascript --skip-install \
 && cd /usr/src/site \
 && npm install --no-audit --no-fund \
 && npm cache clean --force

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="docusaurus" \
      org.opencontainers.image.description="Docusaurus with a starter site, served from the data folder" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV NODE_ENV=development
WORKDIR /site
EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["npx", "docusaurus", "start", "--host", "0.0.0.0", "--port", "3000", "--no-open"]
