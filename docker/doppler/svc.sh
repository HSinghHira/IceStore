#!/bin/bash
# Starts one Doppler part for supervisord. Usage: doppler-svc <name>
set -euo pipefail
svc=${1:?usage: doppler-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1
umask 007

# Each part sees only the settings its container in Doppler's compose file has.
PROVIDER_KEYS="GEMINI_API_KEY DEEPSEEK_API_KEY OPENAI_API_KEY"

# Docker hands stdout/stderr to root; let the part's user write its log.
own_std() { chown "$1" "/proc/$$/fd/1" "/proc/$$/fd/2"; }

case $svc in
  broker)
    # config/, plugins/ and packages/ must stay readable by the bot.
    umask 022
    unset DISCORD_BOT_TOKEN DISCORD_CLIENT_SECRET LAVALINK_PASSWORD YOUTUBE_OAUTH_REFRESH_TOKEN
    cd /srv
    export PYTHONPATH=/srv
    exec python -m broker.main
    ;;
  bot)
    unset $PROVIDER_KEYS DISCORD_CLIENT_SECRET HOST_PROJECT_DIR SESSION_SECRET_KEY
    cd /app
    own_std doppler-bot
    export PYTHONPATH=/usr/local/lib/icestore/python
    # Starts one process per bot, and waits by itself for first-run setup to
    # save the token.
    exec setpriv --reuid=doppler-bot --regid=doppler --init-groups --no-new-privs \
      python -m dopplerbot.supervisor
    ;;
  web)
    unset $PROVIDER_KEYS LAVALINK_PASSWORD LAVALINK_URI YOUTUBE_OAUTH_REFRESH_TOKEN HOST_PROJECT_DIR
    cd /app
    own_std doppler-web
    # A reverse proxy or tunnel on the home network may say what address and
    # scheme (https) a visitor used. Anyone else may not: public pages limit
    # visitors by address.
    PROXIES=127.0.0.0/8,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,100.64.0.0/10,::1,fc00::/7,fe80::/10
    export PYTHONPATH=/usr/local/lib/icestore/python
    exec python /usr/local/lib/icestore/start-web.py \
      setpriv --reuid=doppler-web --regid=doppler --init-groups --no-new-privs \
      uvicorn web.app:app --fd '{fd}' --proxy-headers --forwarded-allow-ips="$PROXIES"
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
