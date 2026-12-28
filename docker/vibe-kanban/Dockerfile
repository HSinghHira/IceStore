# syntax=docker/dockerfile:1.7
#
# Vibe Kanban (the vibe-kanban npm package's server binary, downloaded at
# build time instead of on the first run) with git and the coding agents it
# drives (Claude Code, Codex, Gemini CLI, OpenCode), plus:
#   - nginx in front with a sign-in (HTTP basic auth), because Vibe Kanban
#     itself has none and its agents can run any command;
#   - one IceStore start script that makes that password for this install
#     and runs Vibe Kanban as the user "vibe" (uid 1000).
#
# The daily bumper (update-upstream.yml) moves the Node tag below.

# auto-update: keep-major
FROM node:24.24.0-trixie-slim

ARG VIBE_KANBAN_VERSION=0.1.48
ARG VIBE_KANBAN_TAG=v0.1.48.1796459290
ARG TARGETARCH
ENV NPM_CONFIG_PREFIX=/opt/vibe-cli \
    PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/opt/vibe-cli/bin:/data/home/.local/bin \
    HOME=/data/home
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git openssh-client procps unzip \
      python3 make g++ ripgrep nginx openssl less nano jq \
 && rm -rf /var/lib/apt/lists/* \
 && rm -f /etc/nginx/sites-enabled/default \
 && case "${TARGETARCH:-amd64}" in arm64) plat=linux-arm64 ;; *) plat=linux-x64 ;; esac \
 && curl -fsSL -o /tmp/vk.zip "https://github.com/BloopAI/vibe-kanban/releases/download/${VIBE_KANBAN_TAG}/${plat}-vibe-kanban.zip" \
 && mkdir -p /opt/vibe-kanban && unzip -q /tmp/vk.zip -d /opt/vibe-kanban && rm /tmp/vk.zip \
 && chmod +x /opt/vibe-kanban/vibe-kanban \
 && npm install --global \
      @anthropic-ai/claude-code@2.1.358 \
      @google/gemini-cli@0.74.1 \
      @openai/codex@0.180.0 \
      opencode-ai@1.19.6 \
 && npm cache clean --force \
 && rm -rf /home/node \
 && usermod --login vibe --home /data/home --shell /bin/bash node \
 && groupmod --new-name vibe node \
 && chown -R vibe:vibe /opt/vibe-cli

COPY nginx.conf /etc/nginx/conf.d/vibe-kanban.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh \
 && nginx -t 2>/dev/null || true

LABEL org.opencontainers.image.title="vibe-kanban" \
      org.opencontainers.image.description="Vibe Kanban with coding agents and a per-install sign-in" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore" \
      org.opencontainers.image.version="${VIBE_KANBAN_VERSION}"

WORKDIR /data/repos
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
