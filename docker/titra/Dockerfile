# syntax=docker/dockerfile:1.7
#
# Titra with MongoDB inside: upstream runs titraio/titra and mongo:8.0 as
# two containers. Here the official MongoDB 8.0 image is the base, and
# Titra's built app and the same Node.js major are copied in from their
# own images. One start script runs mongod on 127.0.0.1 with its files in
# /data/mongodb, then Titra.
#
# Titra's Alpine image keeps bcrypt prebuilds for glibc too, so the app
# runs as it is on this Ubuntu base.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM titraio/titra:v1.3.0 AS img-titra
FROM node:26.15.1-trixie-slim AS img-node

# auto-update: keep-minor (upstream's compose uses mongo:8.0)
FROM mongo:8.0.40

COPY --from=img-node /usr/local/bin/node /usr/local/bin/node
COPY --from=img-titra /app /app
COPY icestore-start.sh /usr/local/bin/icestore-start
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends libatomic1 libstdc++6; \
    rm -rf /var/lib/apt/lists/*; \
    chmod +x /usr/local/bin/icestore-start; \
    node --version; \
    chown -R mongodb:mongodb /app

LABEL org.opencontainers.image.title="titra" \
      org.opencontainers.image.description="Titra with MongoDB inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PORT=3000 MONGO_URL=mongodb://127.0.0.1:27017/titra?directConnection=true
WORKDIR /app
EXPOSE 3000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD node -e "fetch('http://127.0.0.1:3000/').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["node", "bundle/main.js"]
