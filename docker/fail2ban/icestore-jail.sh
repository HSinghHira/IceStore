#!/usr/bin/with-contenv bash
# shellcheck shell=bash
# Upstream's jail.conf has no ban action set, so turning on any jail fails
# with "interpolation key 'banaction'". Make a jail.local with the iptables
# ban actions once, if there is none; it is yours to change after that.
LOCAL=/config/fail2ban/jail.local
if [ ! -e "$LOCAL" ]; then
  cat > "$LOCAL" <<'CONF'
# Made by IceStore on first start. Change it freely; it is never replaced.
[DEFAULT]
banaction = iptables-multiport
banaction_allports = iptables-allports
# INPUT protects services on ZimaOS itself, like SSH. For a jail that guards
# an app in a container, set chain = DOCKER-USER in that jail.
chain = INPUT
CONF
  lsiown abc:abc "$LOCAL"
  echo "[icestore] made /config/fail2ban/jail.local with the iptables ban actions"
fi
