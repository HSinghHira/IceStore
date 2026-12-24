#!/bin/sh
# IceStore start script for Goploader.
#
# Goploader reads conf.yml and, when it is missing, only shows a setup page
# that writes the file and then needs a restart. This script writes conf.yml
# from the app settings on every start instead, so the app works right away
# and a changed setting takes effect after a restart. Blank settings (ZimaOS
# passes them as empty strings) keep upstream's defaults.
set -eu
DATA=${GOPLOADER_DATA:-/data}
mkdir -p "$DATA/up"

# name_server is the address put in the links Goploader hands out: the host
# and port of PUBLIC_URL, without the scheme or a path.
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7467}
ns=${PUBLIC_URL#*://}
ns=${ns%%/*}
[ -n "$ns" ] || ns=localhost:7467

yaml_str() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/''/g")"; }
num() { case ${1:-} in ''|*[!0-9.]*) printf '%s' "$2" ;; *) printf '%s' "$1" ;; esac; }
bool() { case ${1:-} in true|TRUE|True|1|yes) echo true ;; false|FALSE|False|0|no) echo false ;; *) echo "$2" ;; esac; }
level() { case ${1:-} in debug|info|error|disabled) echo "$1" ;; *) echo info ;; esac; }

umask 027
cat > "$DATA/conf.yml.tmp" <<EOC
# Written by the IceStore start script on every start from the app
# settings. Edits here are lost; change the settings in ZimaOS instead.
name_server: $(yaml_str "$ns")
host: ""
port: 8080
append_port: false
token: $(yaml_str "${GOPLOADER_TOKEN:-}")
serve_https: false
upload_dir: $DATA/up/
db: $DATA/goploader.db
uniuri_length: $(num "${GOPLOADER_UNIURI_LENGTH:-}" 10)
key_length: 16
size_limit: $(num "${GOPLOADER_SIZE_LIMIT:-}" 20)
view_limit: $(num "${GOPLOADER_VIEW_LIMIT:-}" 5)
disk_quota: $(num "${GOPLOADER_DISK_QUOTA:-}" 0)
loglevel: $(level "${GOPLOADER_LOGLEVEL:-}")
stats: $(bool "${GOPLOADER_STATS:-}" true)
sensitive_mode: $(bool "${GOPLOADER_SENSITIVE_MODE:-}" false)
no_web: false
fulldoc: $(bool "${GOPLOADER_FULLDOC:-}" false)
always_download: $(bool "${GOPLOADER_ALWAYS_DOWNLOAD:-}" false)
disable_encryption: $(bool "${GOPLOADER_DISABLE_ENCRYPTION:-}" false)
prometheus_enabled: false
EOC
mv "$DATA/conf.yml.tmp" "$DATA/conf.yml"
chown -R gpldr:gpldr "$DATA"

echo "[icestore] Goploader on port 8080, links use $ns"
[ -n "${GOPLOADER_TOKEN:-}" ] && echo "[icestore] uploads need the token set in GOPLOADER_TOKEN"
cd "$DATA"
exec su-exec gpldr:gpldr /usr/local/bin/gpldr -c "$DATA/conf.yml" "$@"
