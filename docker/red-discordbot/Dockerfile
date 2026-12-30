# syntax=docker/dockerfile:1.7
#
# Red-DiscordBot for IceStore.
#
# Upstream (github.com/Cog-Creators/Red-DiscordBot) publishes no image: Red is
# a Python package installed with pip. This image is the official Python 3.11
# image (Red 3.5 supports Python 3.8 to 3.11 only) with Red installed from
# PyPI, plus what upstream's Debian 12 guide asks for: git (Downloader cog),
# build-essential (cogs whose requirements compile C code) and Java 17 (the
# Audio cog's managed Lavalink server).
#
# Red has no web page of its own, and ZimaOS needs one to open, so BusyBox
# httpd serves a small read-only status page on port 8080 (whether the bot
# runs, whether a token is set, the end of Red's log).
#
# The daily bumper (update-upstream.yml) moves the Python tag below, staying on
# 3.11. To update Red, change RED_VERSION (and x-casaos.version in the compose
# file), bump docker/red-discordbot/VERSION and rebuild.

# auto-update: keep-minor
FROM python:3.11.18-slim-bookworm

ARG RED_VERSION=3.5.26

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      git build-essential openjdk-17-jre-headless busybox procps tini tzdata ca-certificates; \
    rm -rf /var/lib/apt/lists/*; \
    python -m venv /opt/red; \
    /opt/red/bin/pip install --no-cache-dir -U pip wheel; \
    /opt/red/bin/pip install --no-cache-dir "Red-DiscordBot==${RED_VERSION}"; \
    /opt/red/bin/redbot --version; \
    busybox httpd --help >/dev/null 2>&1 || { echo "busybox has no httpd"; exit 1; }

# Every path Red uses lives in /data, so the instance, its settings, cogs and
# the cogs' Python packages survive updates. Set here (not only in the start
# script) so `redbot-setup` and `redbot` from the app's terminal see them too.
ENV PATH=/opt/red/bin:$PATH \
    HOME=/data/home \
    XDG_CONFIG_HOME=/data/config \
    PYTHONUNBUFFERED=1 \
    RED_INSTANCE=icestore

COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init
COPY --chmod=755 status/ /usr/local/share/icestore-status/

LABEL org.opencontainers.image.title="red-discordbot" \
      org.opencontainers.image.description="Red-DiscordBot with Audio (Java 17) and an IceStore status page on port 8080" \
      org.opencontainers.image.version="${RED_VERSION}" \
      org.opencontainers.image.licenses="GPL-3.0-only" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /data
EXPOSE 8080
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD busybox wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1

# tini is PID 1: it passes signals on and reaps what the start script leaves.
ENTRYPOINT ["tini", "--", "/usr/local/bin/icestore-init"]
CMD []
