# syntax=docker/dockerfile:1.7
#
# Doppler for IceStore, in one container. Upstream runs three containers
# built from the same source (bot, web dashboard, service broker); here they
# are three supervisord programs, each kept to what its upstream container
# could reach:
#   broker  root, the only one with the Docker socket, the provider keys
#           (/data/secrets) and write access to config/ and plugins/
#   bot     user doppler-bot: plugin code runs here, so it gets no socket,
#           no secrets and only read access to config/ and plugins/
#   web     user doppler-web: the dashboard on port 8000 and its .env
#           (bot token, OAuth client secret, session key)
# Upstream publishes no image, so this one is built from its source.
#
# DOPPLER_REF is a commit on upstream's dev branch, not the v0.5.0 tag: the
# official plugins moved to omka-1337/doppler-plugins after 0.5.0, and the
# 0.5.0 broker looks for them on a branch that no longer exists, so nothing
# could be installed. Move to the next release tag once upstream tags one.
# To update, change DOPPLER_REF below (and x-casaos.version in the compose
# file), bump docker/doppler/VERSION and rebuild.

ARG DOPPLER_REF=bc21b85fc22d7a1433f602bc9e2f2a76a382e03a

# auto-update: keep-minor (upstream's own image is python 3.11)
FROM python:3.11.18-slim-trixie
ARG DOPPLER_REF
ENV DEBIAN_FRONTEND=noninteractive PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends supervisor curl ca-certificates openssl tzdata procps util-linux; \
    rm -rf /var/lib/apt/lists/*

ADD https://github.com/omka-1337/doppler/archive/${DOPPLER_REF}.tar.gz /tmp/doppler.tar.gz
RUN set -eux; \
    mkdir -p /tmp/src /app /srv/dopplerbot/plugins; \
    tar -xzf /tmp/doppler.tar.gz -C /tmp/src --strip-components=1; \
    cd /tmp/src; \
    pip install --no-cache-dir -r requirements.txt -r broker/requirements.txt; \
    cp -a dopplerbot web utils config secrets documentation.md CHANGELOG.md LICENSE README.md /app/; \
    cp -a docs /app/ 2>/dev/null || true; \
    # The broker, laid out as upstream's broker/Dockerfile does.
    cp -a broker /srv/broker; \
    cp dopplerbot/__init__.py /srv/dopplerbot/__init__.py; \
    cp dopplerbot/plugins/manifest.py /srv/dopplerbot/plugins/manifest.py; \
    touch /srv/dopplerbot/plugins/__init__.py; \
    # Upstream finds its parts by compose container name; here they share
    # one container, so they talk over 127.0.0.1 and listen only there.
    grep -rl 'doppler_discord_bot:8001\|doppler_service_broker:8002' /app /srv \
      | xargs sed -i -e 's#doppler_discord_bot:8001#127.0.0.1:8001#g' -e 's#doppler_service_broker:8002#127.0.0.1:8002#g'; \
    grep -q 'TCPSite(runner, "0.0.0.0", 8001)' /app/dopplerbot/bot.py; \
    sed -i 's#TCPSite(runner, "0.0.0.0", 8001)#TCPSite(runner, "127.0.0.1", 8001)#' /app/dopplerbot/bot.py; \
    grep -q 'host="0.0.0.0", port=8002' /srv/broker/main.py; \
    sed -i 's#host="0.0.0.0", port=8002#host="127.0.0.1", port=8002#' /srv/broker/main.py; \
    ! grep -rq 'doppler_discord_bot\|doppler_service_broker' /app /srv --include=*.py; \
    # The broker's folders are upstream's mounts; here they are in /data
    # (real paths, so it can tell a plugin's folder from the host's side).
    grep -q 'Path("/config")' /srv/broker/sources.py; \
    grep -q 'Path("/plugins")' /srv/broker/sources.py; \
    grep -q 'Path("/secrets")' /srv/broker/secret_store.py; \
    sed -i -e 's#Path("/config")#Path("/data/config")#' -e 's#Path("/plugins")#Path("/data/plugins")#' /srv/broker/sources.py; \
    sed -i 's#Path("/secrets")#Path("/data/secrets")#' /srv/broker/secret_store.py; \
    # Upstream's defaults, kept for a new install's config/.
    cp -a /app/config /usr/local/share/doppler-config; \
    # The folders the parts write live in /data (made by icestore-init).
    rm -rf /app/config /app/secrets; \
    ln -s /data/config /app/config; \
    ln -s /data/plugins /app/plugins; \
    ln -s /data/savedata /app/savedata; \
    ln -s /data/logs /app/logs; \
    ln -s /data/web/.env /app/.env; \
    rm -rf /tmp/src /tmp/doppler.tar.gz /root/.cache; \
    chmod -R a+rX /app /srv; \
    groupadd --system doppler; \
    useradd --system --home /app --gid doppler --shell /usr/sbin/nologin doppler-bot; \
    useradd --system --home /app --gid doppler --shell /usr/sbin/nologin doppler-web

WORKDIR /app
ENV BROKER_URL=http://127.0.0.1:8002

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/doppler-svc
COPY host-dir.py /usr/local/lib/icestore/host-dir.py
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/doppler-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="doppler" \
      org.opencontainers.image.description="Doppler Discord bot with its web dashboard and plugin broker, built from upstream source" \
      org.opencontainers.image.version="0.5.0-bc21b85" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8000
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8000/static/style.css || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
