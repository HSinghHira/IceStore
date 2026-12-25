#!/bin/sh
# IceStore start script for the Luanti server.
#   /data/minetest.conf   server settings, written on the first start
#   /data/worlds/world    the world
#   /data/games, /data/mods  extra games and mods (Luanti's user folder is /data)
# The how-to-join page is served on TCP 8080, then the server runs as
# upstream's minetest user.
set -eu

DATA=/data
CONF=$DATA/minetest.conf
mkdir -p "$DATA/worlds" "$DATA/games" "$DATA/mods"

if [ ! -f "$CONF" ]; then
  echo "[icestore] writing $CONF"
  cat > "$CONF" <<CONF
# Luanti server settings. Edit this file in the Files app, then restart
# the app. Every setting is listed in /etc/minetest/minetest.conf in the
# container and at https://docs.luanti.org/
server_name = ${SERVER_NAME:-Luanti on ZimaOS}
server_description = ${SERVER_DESCRIPTION:-A Luanti server}
motd = ${MOTD:-Welcome!}
default_game = ${DEFAULT_GAME:-minetest_game}
max_users = ${MAX_USERS:-15}
creative_mode = ${CREATIVE_MODE:-false}
enable_damage = ${ENABLE_DAMAGE:-true}
server_announce = false
# Docker networks often have no IPv6, and an IPv6 socket then fails.
ipv6_server = false
CONF
fi

# Settings from the app's environment win over the file on every start.
set_conf() {
  [ -n "$2" ] || return 0
  if grep -q "^$1 *=" "$CONF"; then
    sed -i "s|^$1 *=.*|$1 = $2|" "$CONF"
  else
    printf '%s = %s\n' "$1" "$2" >> "$CONF"
  fi
}
set_conf name "${ADMIN_NAME:-}"
set_conf server_name "${SERVER_NAME:-}"
set_conf default_game "${DEFAULT_GAME:-}"
set_conf max_users "${MAX_USERS:-}"
set_conf creative_mode "${CREATIVE_MODE:-}"
set_conf enable_damage "${ENABLE_DAMAGE:-}"
set_conf default_password "${DEFAULT_PASSWORD:-}"

chown -R minetest:minetest "$DATA"
game=$(sed -n 's/^default_game *= *//p' "$CONF" | tail -n 1)

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  echo "[icestore] dry run: config at $CONF, game ${game:-minetest_game}"
  exit 0
fi

setpriv --reuid=minetest --regid=minetest --init-groups \
  busybox-extras httpd -f -p 8080 -h /usr/local/share/icestore/www &

export HOME=$DATA
exec setpriv --reuid=minetest --regid=minetest --init-groups \
  env HOME="$DATA" "$@" --config "$CONF" --world "$DATA/worlds/world" \
  --gameid "${game:-minetest_game}" --port 30000
