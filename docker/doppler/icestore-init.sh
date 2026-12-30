#!/bin/bash
# IceStore start script for Doppler. Lays out /data the way upstream's three
# containers mount it, makes this install's Lavalink password, finds the host
# path of /data for the broker, then hands over to supervisord
# (broker, bot, web).
set -euo pipefail

DATA=${AIO_DATA:-/data}
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

STATE=$DATA/state
mkdir -p "$STATE" "$DATA/config" "$DATA/plugins" "$DATA/secrets" "$DATA/savedata" "$DATA/logs" "$DATA/web"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"
ensure_secret LAVALINK_PASSWORD 16

# Blank settings from the app settings mean "use the default".
for v in DISCORD_BOT_TOKEN DISCORD_CLIENT_SECRET LAVALINK_PASSWORD LAVALINK_URI \
         YOUTUBE_OAUTH_REFRESH_TOKEN GEMINI_API_KEY DEEPSEEK_API_KEY OPENAI_API_KEY \
         DEEPL_API_KEY GOOGLE_TRANSLATE_API_KEY HOST_PROJECT_DIR; do
  [ -n "${!v:-}" ] || unset "$v"
done
export LAVALINK_PASSWORD=${LAVALINK_PASSWORD:-$(secret LAVALINK_PASSWORD)}

# The default plugin sources (upstream's config/sources.json) on a new install.
if [ ! -e "$DATA/config/sources.json" ] && [ -d /usr/local/share/doppler-config ]; then
  cp -a /usr/local/share/doppler-config/. "$DATA/config/"
fi
touch "$DATA/web/.env"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8453"
cred_note "Open the address above and paste your Discord bot token and OAuth2 client secret on the setup page."
cred_note "The setup page shows the redirect address to add under OAuth2 > Redirects in the Discord Developer Portal."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  env | grep -E '^(LAVALINK|DISCORD|HOST_PROJECT)' | sed 's/\(PASSWORD\|TOKEN\|SECRET\)=.*/\1=***/'
  log "dry run finished"
  exit 0
fi

# Who may touch what (upstream enforced this with read-only mounts):
#   config/ plugins/ secrets/   written by the broker (root) only; the bot
#                                reads config/ and plugins/, never secrets/
#   savedata/ logs/             shared by the bot and the dashboard
#   web/.env                    the dashboard's own secrets, nobody else's
chown -R root:root "$DATA/config" "$DATA/plugins" "$DATA/secrets"
chmod -R u+rwX,go+rX,go-w "$DATA/config" "$DATA/plugins"
chmod 700 "$DATA/secrets"
# SQLite makes its files 0644 minus the umask, so the shared database is made
# here, group-writable, for the dashboard to save settings in too.
[ -e "$DATA/savedata/bot.db" ] || touch "$DATA/savedata/bot.db"
chown -R doppler-bot:doppler "$DATA/savedata" "$DATA/logs"
chmod -R u+rwX,g+rwX,o-rwx "$DATA/savedata" "$DATA/logs"
find "$DATA/savedata" "$DATA/logs" -type d -exec chmod g+s {} +
chown -R doppler-web:doppler "$DATA/web"
chmod 700 "$DATA/web"
chmod 600 "$DATA/web/.env"
chmod 755 "$DATA"
chmod 700 "$STATE"

if [ ! -S /var/run/docker.sock ]; then
  log "WARNING: /var/run/docker.sock is not mounted. Plugins that need a side container (Music's Lavalink) will not start."
fi

# Where /data is on the host, for the broker's bind mounts.
if [ -z "${HOST_PROJECT_DIR:-}" ]; then
  HOST_PROJECT_DIR=$(python3 /usr/local/lib/icestore/host-dir.py "$DATA" || true)
fi
if [ -n "${HOST_PROJECT_DIR:-}" ]; then
  export HOST_PROJECT_DIR
  log "host folder for plugin side containers: $HOST_PROJECT_DIR"
else
  log "WARNING: could not tell where /data is on the host; set HOST_PROJECT_DIR to that folder for the Music plugin."
fi

# Side containers the broker started are removed when Doppler stops, so the
# app's network can be removed on uninstall. The bot starts them again when
# its plugins load.
cleanup() {
  [ -n "${sv:-}" ] && kill -TERM "$sv" 2>/dev/null && wait "$sv" || true
  python3 - <<'PY' || true
import docker
try:
    c = docker.from_env()
    for k in c.containers.list(all=True, filters={"label": "doppler.managed=true"}):
        print(f"[icestore] removing side container {k.name}")
        k.remove(force=True)
except Exception as e:
    print(f"[icestore] could not remove side containers: {e}")
PY
  exit 0
}
trap cleanup TERM INT

/usr/bin/supervisord -n -c /etc/supervisor/icestore.conf &
sv=$!
wait "$sv" || true
cleanup
