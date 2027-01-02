# syntax=docker/dockerfile:1.7
#
# Doppler for IceStore, in one container, built from HSinghHira/doppler (which
# is based on omka-1337/doppler). Its compose file runs three containers (bots,
# web dashboard, service broker); here they are three supervisord programs,
# each kept to what its own container could reach:
#   broker  root, the only one with the Docker socket, the provider keys
#           (/data/secrets) and write access to config/, plugins/ and packages/
#   bot     user doppler-bot: a supervisor with one process per bot. Plugin
#           code runs here, so it gets no socket, no secrets, no dashboard
#           token and only read access to config/, plugins/ and packages/
#   web     user doppler-web: the dashboard on port 8000, its .env (bot token,
#           OAuth client secret, session key) and the token that proves to the
#           broker that a request is the dashboard's (/run/doppler-access)
#
# To update, set DOPPLER_REF below to a commit of the releases branch (and
# x-casaos.version in the compose file), bump docker/doppler/VERSION and
# rebuild.

<<<<<<< Updated upstream
ARG DOPPLER_REF=0a28ba0f9023f4cf5f396d31eb344a0a3ec6233c
=======
ARG DOPPLER_REF=4fb459dc0ccf73621cc88873bc8e6d4e69c20099
>>>>>>> Stashed changes

# Doppler's own image is python 3.11, and packages approved for plugins are
# installed for that version. The next comment must stay right above FROM.
# auto-update: keep-minor
FROM python:3.11.18-slim-trixie
ARG DOPPLER_REF
ENV DEBIAN_FRONTEND=noninteractive PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends supervisor curl ca-certificates openssl tzdata procps util-linux \
      # For the images plugins draw, as in Doppler's own Dockerfile.
      fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji libfribidi0; \
    rm -rf /var/lib/apt/lists/*

ADD https://github.com/HSinghHira/doppler/archive/${DOPPLER_REF}.tar.gz /tmp/doppler.tar.gz
RUN set -eux; \
    mkdir -p /tmp/src /app /srv/dopplerbot/plugins; \
    tar -xzf /tmp/doppler.tar.gz -C /tmp/src --strip-components=1; \
    cd /tmp/src; \
    pip install --no-cache-dir -r requirements.txt -r broker/requirements.txt; \
    cp -a dopplerbot web utils config secrets documentation.md CHANGELOG.md LICENSE README.md /app/; \
    cp -a docs /app/ 2>/dev/null || true; \
    # The broker, laid out as its broker/Dockerfile does.
    cp -a broker /srv/broker; \
    cp dopplerbot/__init__.py /srv/dopplerbot/__init__.py; \
    cp dopplerbot/plugins/manifest.py /srv/dopplerbot/plugins/manifest.py; \
    touch /srv/dopplerbot/plugins/__init__.py; \
    # Doppler finds its parts by compose container name; here they share one
    # container, so they talk over 127.0.0.1 and listen only there.
    grep -rl 'doppler_discord_bot\|doppler_service_broker' /app /srv --include=*.py \
      | xargs sed -i 's#doppler_discord_bot\|doppler_service_broker#127.0.0.1#g'; \
    grep -q 'TCPSite(runner, "0.0.0.0", port)' /app/dopplerbot/bot.py; \
    sed -i 's#TCPSite(runner, "0.0.0.0", port)#TCPSite(runner, "127.0.0.1", port)#' /app/dopplerbot/bot.py; \
    grep -q 'host="0.0.0.0", port=8002' /srv/broker/main.py; \
    # reuse_port: see hold-ports.py.
    sed -i 's#host="0.0.0.0", port=8002#host="127.0.0.1", port=8002, reuse_port=True#' /srv/broker/main.py; \
    # The broker's folders are mounts in compose; here they are in /data (real
    # paths, so it can tell a plugin's folder from the host's side).
    grep -q 'Path("/config")' /srv/broker/sources.py; \
    grep -q 'Path("/plugins")' /srv/broker/sources.py; \
    grep -q 'Path("/packages")' /srv/broker/packages.py; \
    grep -q 'Path("/secrets")' /srv/broker/secret_store.py; \
    sed -i -e 's#Path("/config")#Path("/data/config")#' -e 's#Path("/plugins")#Path("/data/plugins")#' /srv/broker/sources.py; \
    sed -i 's#Path("/packages")#Path("/data/packages")#' /srv/broker/packages.py; \
    sed -i 's#Path("/secrets")#Path("/data/secrets")#' /srv/broker/secret_store.py; \
    # The dashboard's token, in a folder only root and the dashboard may enter
    # (icestore-init). The dashboard is not root here, so its group may read it.
    grep -q 'Path("/access/token")' /srv/broker/access.py; \
    grep -q 'staging.chmod(0o600)' /srv/broker/access.py; \
    grep -q 'Path("/access/token")' /app/web/app.py; \
    sed -i 's#Path("/access/token")#Path("/run/doppler-access/token")#' /srv/broker/access.py /app/web/app.py; \
    sed -i 's#staging.chmod(0o600)#staging.chmod(0o640)#' /srv/broker/access.py; \
    # Doppler's defaults, kept for a new install's config/.
    cp -a /app/config /usr/local/share/doppler-config; \
    # The folders the parts write live in /data (made by icestore-init).
    rm -rf /app/config /app/secrets; \
    ln -s /data/config /app/config; \
    ln -s /data/plugins /app/plugins; \
    ln -s /data/packages /app/packages; \
    ln -s /data/savedata /app/savedata; \
    ln -s /data/logs /app/logs; \
    ln -s /data/web/.env /app/.env; \
    rm -rf /tmp/src /tmp/doppler.tar.gz /root/.cache; \
    chmod -R a+rX /app /srv; \
    # Fixed ids, far from the ones systems give out: the Docker socket belongs
    # to a group of the host, and a matching number would open it to the bot.
    groupadd --gid 47810 doppler; \
    groupadd --gid 47811 doppler-access; \
    useradd --uid 47810 --no-create-home --home /app --gid doppler --shell /usr/sbin/nologin doppler-bot; \
    useradd --uid 47811 --no-create-home --home /app --gid doppler --groups doppler-access --shell /usr/sbin/nologin doppler-web

WORKDIR /app
ENV BROKER_URL=http://127.0.0.1:8002 BOT_HOST=127.0.0.1
# Where Doppler looks for a newer version of this image: the pin and the
# release_notes in there are what the dashboard offers an owner. The pin moves
# only after the image is pushed.
ENV DOPPLER_UPDATE_FEED=https://raw.githubusercontent.com/HSinghHira/IceStore/main/Apps/doppler/docker-compose.yml

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/doppler-svc
COPY host-dir.py hold-ports.py start-web.py /usr/local/lib/icestore/
COPY python /usr/local/lib/icestore/python
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/doppler-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="doppler" \
      org.opencontainers.image.description="Doppler Discord bot with its web dashboard and plugin broker, built from HSinghHira/doppler" \
<<<<<<< Updated upstream
      org.opencontainers.image.version="0.5.0-0a28ba0" \
=======
      org.opencontainers.image.version="0.5.0-4fb459d" \
>>>>>>> Stashed changes
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8000
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8000/static/style.css || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
