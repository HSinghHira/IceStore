# syntax=docker/dockerfile:1.7
#
# MyMangaDB has no published image (upstream builds a frontend and a backend
# image from the repository, behind Traefik). This builds both from the
# release source in one image: the React frontend with Node (served by nginx,
# which passes /api/ to the backend, as upstream's frontend image does) and
# the FastAPI backend with Python. One IceStore start script replaces the
# default admin/admin and guest/guest passwords on the first start.

ARG MMDB_VERSION=2.9.0

FROM node:24.24.0-trixie-slim AS img-node

FROM img-node AS img-build
ARG MMDB_VERSION
ADD https://codeload.github.com/FabianRolfMatthiasNoll/MyMangaDB/tar.gz/refs/tags/v${MMDB_VERSION} /tmp/src.tgz
RUN mkdir -p /src && tar -xzf /tmp/src.tgz -C /src --strip-components=1
WORKDIR /src/frontend
RUN rm -f .env && npm ci --no-audit --no-fund && VITE_API_URL="" npm run build

FROM python:3.13.18-slim-trixie
ARG MMDB_VERSION
RUN apt-get update && apt-get install -y --no-install-recommends nginx \
 && rm -rf /var/lib/apt/lists/* /etc/nginx/sites-enabled/default
WORKDIR /app
COPY --from=img-build /src/backend /app/backend
RUN pip install --no-cache-dir -r /app/backend/requirements.txt && mkdir -p /app/data
COPY --from=img-build /src/frontend/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/mymangadb.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mymangadb" \
      org.opencontainers.image.description="MyMangaDB ${MMDB_VERSION} (frontend and backend) built from the release source" \
      org.opencontainers.image.version="${MMDB_VERSION}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PYTHONPATH=/app DOCKER_MODE=true
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["uvicorn", "backend.app.main:app", "--host", "127.0.0.1", "--port", "8000"]
