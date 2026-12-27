#!/bin/bash
# Upstream's entrypoint ends with `exec supervisord`. It runs the database
# migrations first, so the start script starts PostgreSQL, RabbitMQ, Redis
# and memcached by hand before it; this shim (first on PATH) stops them
# again just before supervisord starts them as its own programs
# (/etc/supervisor/conf.d/icestore-services.conf).
#
# Upstream's supervisord.conf asks for 40000 open files (its compose file
# raises the limit); raise it as far as this host allows, and lower that
# setting when the host allows less.
/usr/local/bin/zulip-svc stop-all
ulimit -n 1048576 2>/dev/null || ulimit -n "$(ulimit -Hn)" 2>/dev/null || true
nofile=$(ulimit -n)
if [ "$nofile" != unlimited ] && [ "$nofile" -lt 40000 ]; then
  echo "[icestore] only $nofile open files allowed; supervisord minfds lowered to match"
  sed -i "s/^minfds=.*/minfds=$nofile/" /etc/supervisor/supervisord.conf
fi
# Upstream's nginx sites also listen on IPv6; on a host without it nginx
# would not start, so drop those lines there.
if [ ! -e /proc/net/if_inet6 ]; then
  sed -i '/listen \[::\]/d' /etc/nginx/sites-available/zulip-enterprise /etc/nginx/sites-available/default 2>/dev/null || true
fi
# Over plain http (PUBLIC_URL http://...) Zulip's nginx refuses requests
# that came without a TLS proxy in front. On the LAN there is none, so
# drop that one check; https setups keep it.
if [ "${SETTING_EXTERNAL_URI_SCHEME:-https://}" = "http://" ]; then
  sed -i '/"~^http:\$" "Request came in over HTTP, with no proxy headers/d' /etc/nginx/zulip-include/trusted-proto
fi
exec /usr/bin/supervisord "$@"
