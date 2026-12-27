# syntax=docker/dockerfile:1.7
#
# Floorcery for IceStore.
#
# Floorcery is a floor planner that runs in the browser (plans are kept in
# the browser and exported as files). Upstream publishes no image and no
# release tags, so this image builds one commit of
# github.com/kafk3d/floorcery with `npm run build` and serves the static
# files with nginx.
#
# To update, change FLOORCERY_REF below (and x-casaos.version in the
# compose file), bump docker/floorcery/VERSION and rebuild.

ARG FLOORCERY_REF=a8162e8c4218af26f5333b86038a76b1fe635edf

FROM node:26.15.1-alpine AS img-node

FROM img-node AS build
ARG FLOORCERY_REF
ADD https://github.com/kafk3d/floorcery/archive/${FLOORCERY_REF}.tar.gz /tmp/src.tar.gz
WORKDIR /src
RUN set -eux; \
    tar -xzf /tmp/src.tar.gz -C /src --strip-components=1; \
    npm ci --no-audit --no-fund --ignore-scripts; \
    npm run build; \
    test -f dist/index.html; \
    rm -f dist/_headers; \
    cp LICENSE dist/LICENSE.txt

FROM nginx:1.31.11-alpine
ARG FLOORCERY_REF
RUN rm -rf /usr/share/nginx/html/*
COPY --from=build /src/dist/ /usr/share/nginx/html/
COPY nginx.conf /etc/nginx/conf.d/default.conf

LABEL org.opencontainers.image.title="floorcery" \
      org.opencontainers.image.description="Floorcery floor planner, built from upstream source and served by nginx" \
      org.opencontainers.image.version="${FLOORCERY_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q --spider http://127.0.0.1/ || exit 1

# upstream nginx image's own entrypoint and command
ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
