#!/bin/sh
# IceStore start script for Starbase 80. The page is built from
# /app/src/config/config.json on every start; when the data folder has none
# yet, write a starter one so the first build works. Edit it in the Files
# app and restart the app to see your changes.
set -eu

CONF=/app/src/config
mkdir -p "$CONF" /app/public/icons
if [ ! -s "$CONF/config.json" ]; then
  echo "[icestore] first start: writing $CONF/config.json"
  cat > "$CONF/config.json" <<'JSONEOF'
[
	{
		"category": "Home server",
		"services": [
			{
				"name": "ZimaOS",
				"uri": "/",
				"description": "Edit config.json in this app's data folder to add your own links",
				"icon": "mdi-server",
				"iconColor": "blue-500"
			},
			{
				"name": "Starbase 80",
				"uri": "https://github.com/notclickable-jordan/starbase-80#configuration",
				"description": "How to write config.json",
				"icon": "mdi-book-open-variant",
				"iconColor": "emerald-500"
			}
		]
	}
]
JSONEOF
fi

exec /app/docker-entrypoint.sh "$@"
