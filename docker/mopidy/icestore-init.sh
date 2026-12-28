#!/bin/bash
# IceStore start script for Mopidy.
#   - /data/secrets.env: Icecast's source and admin passwords, made on the
#     first start (Mopidy uses the source password to send its stream).
#   - /data/mopidy.conf: made on the first start (yours to change after
#     that); its [audio] output always sends to the local Icecast.
#   - /run/icecast/icecast.xml: written on every start.
set -eu
DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/cache" "$DATA/local" "$DATA/config" "$DATA/playlists" /run/icecast /var/log/icecast2
umask 077
touch "$SECRETS"
ensure_secret ICECAST_SOURCE_PASSWORD 18
ensure_secret ICECAST_ADMIN_PASSWORD 18
umask 022
SRC=$(secret ICECAST_SOURCE_PASSWORD)
ADM=$(secret ICECAST_ADMIN_PASSWORD)

cat > /run/icecast/icecast.xml <<XML
<icecast>
  <location>ZimaOS</location>
  <admin>admin@localhost</admin>
  <limits><clients>50</clients><sources>4</sources><queue-size>524288</queue-size>
    <client-timeout>30</client-timeout><header-timeout>15</header-timeout>
    <source-timeout>10</source-timeout><burst-size>65535</burst-size></limits>
  <authentication>
    <source-password>${SRC}</source-password>
    <relay-password>${SRC}</relay-password>
    <admin-user>admin</admin-user>
    <admin-password>${ADM}</admin-password>
  </authentication>
  <hostname>localhost</hostname>
  <listen-socket><port>8000</port></listen-socket>
  <http-headers><header name="Access-Control-Allow-Origin" value="*" /></http-headers>
  <mount type="normal"><mount-name>/mopidy.mp3</mount-name></mount>
  <fileserve>1</fileserve>
  <paths>
    <basedir>/usr/share/icecast2</basedir>
    <logdir>/var/log/icecast2</logdir>
    <webroot>/usr/share/icecast2/web</webroot>
    <adminroot>/usr/share/icecast2/admin</adminroot>
    <alias source="/" destination="/status.xsl"/>
  </paths>
  <logging><accesslog>-</accesslog><errorlog>-</errorlog><loglevel>2</loglevel></logging>
  <security><chroot>0</chroot></security>
</icecast>
XML
ln -sf /dev/stdout /var/log/icecast2/-
chown -R icecast2 /run/icecast /var/log/icecast2

if [ ! -f "$DATA/mopidy.conf" ]; then
  log "first start: writing /data/mopidy.conf"
  cat > "$DATA/mopidy.conf" <<CONF
[core]
cache_dir = /data/cache
config_dir = /data/config
data_dir = /data/local

[http]
hostname = 0.0.0.0
port = 6680
default_app = iris

[mpd]
hostname = 0.0.0.0
port = 6600

[local]
media_dir = /music

[file]
media_dirs = /music|Music

[m3u]
playlists_dir = /data/playlists

[iris]
country = US
locale = en_US
CONF
fi
# The stream output is IceStore's part: keep it pointing at this Icecast.
python3 - "$DATA/mopidy.conf" "$SRC" <<'PY'
import configparser, sys
p, pw = sys.argv[1], sys.argv[2]
c = configparser.RawConfigParser(); c.optionxform = str; c.read(p)
if not c.has_section('audio'): c.add_section('audio')
c.set('audio', 'output', f'lamemp3enc ! shout2send async=false mount=mopidy.mp3 ip=127.0.0.1 port=8000 password={pw}')
with open(p, 'w') as f: c.write(f)
PY
chown -R mopidy "$DATA/cache" "$DATA/local" "$DATA/config" "$DATA/playlists" "$DATA/mopidy.conf"
chmod 600 "$DATA/mopidy.conf"
[ -d /music ] || mkdir -p /music
export MOPIDY_SCAN_ON_START="${MOPIDY_SCAN_ON_START:-true}"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8491/iris/"
cred_add STREAM "http://<your ZimaOS IP>:8492/mopidy.mp3"
cred_add ICECAST_ADMIN "admin / ${ADM}"
cred_note "No sign-in for the player. The Icecast admin password is also in /DATA/AppData/mopidy/data/secrets.env."

exec "$@"
