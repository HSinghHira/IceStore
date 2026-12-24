#!/bin/bash
# IceStore start script for Minimal Git Server. Runs as root on every start.
#
#   /srv/data/config.yml present: used as is (upstream's format, all
#   accounts and keys are yours to manage there).
#   Otherwise /srv/config.yml is written from the app settings:
#     GIT_USER         account name                 (git)
#     SSH_PUBLIC_KEYS  public keys, one per line or separated by ";"
#     GIT_HOSTNAME     address shown in clone URLs  (your ZimaOS IP)
#     GIT_SSH_PORT     port shown in clone URLs     (7506)
# Then the help page is written and upstream's entrypoint takes over.
set -euo pipefail
log() { echo "[icestore] $*"; }

mkdir -p /srv/data /srv/ssh /srv/git /srv/www

GIT_USER=${GIT_USER:-git}
GIT_HOSTNAME=${GIT_HOSTNAME:-localhost}
GIT_SSH_PORT=${GIT_SSH_PORT:-7506}
case $GIT_HOSTNAME in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "GIT_HOSTNAME is still [ZIMAOS-IP-ADDRESS]: replace it with your ZimaOS IP in the app settings so clone URLs are right"
    GIT_HOSTNAME=localhost ;;
esac

if [ -s /srv/data/config.yml ]; then
  log "using your own /srv/data/config.yml"
  cp /srv/data/config.yml /srv/config.yml
else
  [ "${SSH_PUBLIC_KEYS:-}" != CHANGEME ] || SSH_PUBLIC_KEYS=""
  keys=$(printf '%s' "${SSH_PUBLIC_KEYS:-}" | tr ';' '\n' | sed -e 's/^ *//' -e 's/ *$//' | grep -v '^$' || true)
  if [ -z "$keys" ]; then
    log "SSH_PUBLIC_KEYS is empty: nobody can sign in yet. Add your public key (the text in ~/.ssh/id_ed25519.pub) in the app settings."
  fi
  {
    echo "external_hostname: \"$GIT_HOSTNAME\""
    echo "external_port: $GIT_SSH_PORT"
    echo "accounts:"
    echo "  - user: \"$GIT_USER\""
    echo "    uid: 1001"
    if [ -n "$keys" ]; then
      echo "    keys:"
      printf '%s\n' "$keys" | while IFS= read -r k; do
        printf '      - "%s"\n' "${k//\"/}"
      done
    else
      echo "    keys: []"
    fi
  } > /srv/config.yml
fi
chmod 644 /srv/config.yml

# Host keys are made by upstream's first setup step; show them once they exist.
fp=""
if ls /srv/ssh/ssh_host_*_key.pub >/dev/null 2>&1; then
  fp=$(for f in /srv/ssh/ssh_host_*_key.pub; do ssh-keygen -lf "$f"; done)
fi
user=$(yq '.accounts[0].user' /srv/config.yml)
cat > /srv/www/index.html <<HTML
<!doctype html><meta charset="utf-8"><title>Minimal Git Server</title>
<body style="font-family:sans-serif;max-width:46em;margin:3em auto;line-height:1.5">
<h1>Minimal Git Server</h1>
<p>This server speaks Git over SSH on port <b>$GIT_SSH_PORT</b>. There is no web page for repositories.</p>
<h2>Manage repositories</h2>
<pre>ssh $user@$GIT_HOSTNAME -p $GIT_SSH_PORT            # menu: list, create, rename, remove, show
ssh $user@$GIT_HOSTNAME -p $GIT_SSH_PORT create my_repo</pre>
<h2>Clone and push</h2>
<pre>git clone ssh://$user@$GIT_HOSTNAME:$GIT_SSH_PORT/srv/git/$user/my_repo</pre>
<h2>Host key fingerprints</h2>
<pre>${fp:-Made on the first start; reload after a restart.}</pre>
HTML

httpd -p 8080 -h /srv/www

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
cd /srv
exec bin/entrypoint.sh "$@"
