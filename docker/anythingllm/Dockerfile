# syntax=docker/dockerfile:1.7
#
# AnythingLLM, as upstream ships it, plus one IceStore start script that keeps
# its settings file inside the data folder. Upstream's own docker command
# mounts a .env file next to the storage folder; ZimaOS can only bind
# folders, so /app/server/.env becomes a link to /app/server/storage/.env.
# AnythingLLM writes its settings and its own secrets (SIG_KEY, SIG_SALT,
# JWT_SECRET) to that file, so they survive updates.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM mintplexlabs/anythingllm:1.20.0

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="anythingllm" \
      org.opencontainers.image.description="AnythingLLM with its settings file kept in the data folder" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3001
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/bin/bash", "/usr/local/bin/docker-entrypoint.sh"]
