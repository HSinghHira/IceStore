# syntax=docker/dockerfile:1.7
#
# Codeman (the aicodeman npm package) with tmux and the coding agents its own
# image ships (Claude Code, Codex, Gemini CLI, OpenCode), plus one IceStore
# start script that makes the dashboard password for this install, binds the
# dashboard to the network and runs it as the user "codeman" (uid 1000).
#
# Codeman can also start agents in sibling Docker containers through the host's
# Docker socket; IceStore leaves that out, so agents run in this container.
#
# The daily bumper (update-upstream.yml) moves the Node tag below.

# auto-update: keep-major
FROM node:24.24.0-trixie-slim

ARG CODEMAN_VERSION=1.53.0
ENV NPM_CONFIG_PREFIX=/opt/codeman-cli \
    PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/opt/codeman-cli/bin:/home/codeman/.local/bin \
    HOME=/home/codeman \
    CODEMAN_IN_CONTAINER=1 \
    CODEMAN_RESTART_BY_EXIT=1 \
    NODE_ENV=production
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git openssh-client procps \
      python3 make g++ ripgrep tmux libsecret-1-0 openssl less nano jq \
 && rm -rf /var/lib/apt/lists/* \
 && npm install --global --prefix /usr/local "aicodeman@${CODEMAN_VERSION}" \
 && npm install --global \
      @anthropic-ai/claude-code@2.1.358 \
      @google/gemini-cli@0.74.1 \
      @openai/codex@0.180.0 \
      opencode-ai@1.19.6 \
 && npm cache clean --force \
 && rm -rf /home/codeman \
 && usermod --login codeman --home /home/codeman --move-home --shell /bin/bash node \
 && groupmod --new-name codeman node \
 && mkdir -p /cases \
 && chown -R codeman:codeman /opt/codeman-cli /cases /home/codeman

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="codeman" \
      org.opencontainers.image.description="Codeman with tmux, coding agents and a per-install password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /cases
EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "/usr/local/lib/node_modules/aicodeman/dist/index.js", "web"]
