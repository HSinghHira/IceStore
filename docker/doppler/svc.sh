#!/bin/bash
# Starts one Doppler part for supervisord. Usage: doppler-svc <name>
set -euo pipefail
svc=${1:?usage: doppler-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1
umask 007

# Each part sees only the settings its upstream container had.
PROVIDER_KEYS="GEMINI_API_KEY DEEPSEEK_API_KEY OPENAI_API_KEY DEEPL_API_KEY GOOGLE_TRANSLATE_API_KEY"

# Docker hands stdout/stderr to root; let the part's user write its log.
own_std() { chown "$1" "/proc/$$/fd/1" "/proc/$$/fd/2"; }

case $svc in
  broker)
    # config/ and plugins/ must stay readable by the bot.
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
    # Upstream's bot waits by itself for first-run setup to save the token.
    exec setpriv --reuid=doppler-bot --regid=doppler --init-groups python -m dopplerbot.bot
    ;;
  web)
    unset $PROVIDER_KEYS LAVALINK_PASSWORD LAVALINK_URI YOUTUBE_OAUTH_REFRESH_TOKEN HOST_PROJECT_DIR
    cd /app
    own_std doppler-web
    exec setpriv --reuid=doppler-web --regid=doppler --init-groups \
      uvicorn web.app:app --host 0.0.0.0 --port 8000 --proxy-headers --forwarded-allow-ips='*'
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
