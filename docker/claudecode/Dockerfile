# syntax=docker/dockerfile:1.7
#
# worph's Claude Code container, as upstream ships it, plus one IceStore start
# script that gives every install its own login password (made on first
# start, kept in the config folder) and fills in settings left empty in
# ZimaOS. Nothing else is changed.
#
# This replaces the inline `entrypoint:` script the compose file used to
# have: ZimaOS replaces `$` in the compose file twice, so every `$$f` reached
# the shell empty ("cannot create : Directory nonexistent").
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/worph/claude-code-container:1.0.31

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV CLAUDE_CONFIG_DIR=/home/claude/.claude

LABEL org.opencontainers.image.title="claudecode" \
      org.opencontainers.image.description="Claude Code in a browser terminal with a per-install login password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# The script ends with `exec /init`, so s6-overlay still runs as PID 1.
ENTRYPOINT ["/usr/local/bin/icestore-init"]
