#!/bin/sh
# IceStore start script for Goeland.
#  1. First start: write a starter /data/config.toml (Hacker News to HTML
#     files every 6 hours, so something shows without an email server).
#  2. Start the status page (BusyBox httpd on 8080) and a loop that rebuilds
#     it every 30 seconds.
#  3. Run `goeland daemon` as upstream's user 1000, restarting it if it stops.
set -eu
DATA=/data
WWW=/run/goeland-www
mkdir -p "$DATA/digests" "$WWW"

if [ ! -s "$DATA/config.toml" ]; then
  cat > "$DATA/config.toml" <<'EOC'
## Goeland settings, written by IceStore on the first start. Edit this file
## (Files app: AppData/goeland/data/config.toml) and restart the app.
## Every option: https://github.com/slurdge/goeland#usage

loglevel = "info"
database = "/data/goeland.db"
## Run every pipe once when the app starts, then on its own schedule.
run-at-startup = true

## Your email server. Needed only for pipes with destination = "email".
[email]
host = "smtp.example.com"
port = 587
username = "user"
password = "pass"

## Where pipes with destination = "htmlfile" write. The status page lists
## the files in this folder.
[htmlfile]
path = "/data/digests"
filename = "{{.Pipe}} - {{.Today}} - {{.EntryNumber}}.html"

[sources]

[sources.hackernews]
url = "https://hnrss.org/frontpage"
type = "feed"
filters = ["unseen", "digest", "includelink", "toc(title)"]

[pipes]

## Writes a Hacker News digest to /data/digests every 6 hours.
[pipes.hackernews]
source = "hackernews"
destination = "htmlfile"
cron = "@every 6h"

## To get it by email instead: set the [email] section above, then use
##   destination = "email"
##   email_from = "Goeland <goeland@example.com>"
##   email_to = ["you@example.com"]
EOC
  echo "[icestore] wrote a starter /data/config.toml"
fi
chown -R 1000:1000 "$DATA"
touch "$DATA/goeland.log"; chown 1000:1000 "$DATA/goeland.log"

# Status page: rebuilt every 30 seconds.
( while :; do /usr/local/bin/goeland-status "$DATA" "$WWW" || true; sleep 30; done ) &
ln -sfn "$DATA/digests" "$WWW/digests"

# Goeland, restarted when it stops (a config error is shown on the page).
(
  while :; do
    echo "[icestore] starting goeland daemon"
    su-exec 1000:1000 /goeland -c "$DATA/config.toml" daemon "$@" 2>&1 | tee -a "$DATA/goeland.log"
    echo "[icestore] goeland stopped; starting it again in 30 seconds (check config.toml)" | tee -a "$DATA/goeland.log"
    # keep the log small
    tail -n 2000 "$DATA/goeland.log" > "$DATA/goeland.log.tmp" && mv "$DATA/goeland.log.tmp" "$DATA/goeland.log"
    sleep 30
  done
) &

echo "[icestore] status page on port 8080"
exec httpd -f -p 8080 -h "$WWW"
