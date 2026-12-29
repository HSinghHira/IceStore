#!/bin/bash
# IceStore status page (busybox httpd CGI). Read-only: it shows whether the
# tool is running, what to set up, and the end of its log. It takes no input.
# The per-app parts are in /etc/icestore-status.conf.
TITLE=App PROC= HOSTDIR= SETTINGS= LOGS= HELP=
checks() { :; }
extra() { :; }
. /etc/icestore-status.conf

esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }
# Hide anything that looks like a secret before it reaches the page.
mask() { sed -E 's/(^|[^A-Za-z])((token|password|passwd|secret|api[_-]?key|apikey|key)["'"'"' ]*[=:]["'"'"' ]*)[^ &"'"'"',]+/\1\2********/Ig'; }
warn() { printf '<p class="warn">%s</p>\n' "$1"; }
ok() { printf '<p class="ok">%s</p>\n' "$1"; }

printf 'Content-Type: text/html; charset=utf-8\r\nCache-Control: no-store\r\n\r\n'
cat <<HTML
<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="refresh" content="30">
<title>$TITLE status</title>
<style>
:root{color-scheme:light dark;--bg:#f6f7f9;--card:#fff;--fg:#1d2330;--mute:#667085;--line:#e4e7ec;--ok:#067647;--warn:#b54708}
@media(prefers-color-scheme:dark){:root{--bg:#0f1218;--card:#171b23;--fg:#e6e8ec;--mute:#98a2b3;--line:#2a303b;--ok:#47cd89;--warn:#fdb022}}
body{margin:0;background:var(--bg);color:var(--fg);font:15px/1.5 system-ui,-apple-system,Segoe UI,Roboto,sans-serif}
main{max-width:960px;margin:0 auto;padding:24px 16px}
h1{font-size:22px;margin:0 0 4px}h2{font-size:16px;margin:0 0 10px}
.sub{color:var(--mute);margin:0 0 20px}
.card{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:16px 18px;margin:0 0 16px}
.ok{color:var(--ok);font-weight:600;margin:4px 0}.warn{color:var(--warn);font-weight:600;margin:4px 0}
code{background:var(--bg);border:1px solid var(--line);border-radius:5px;padding:1px 5px;font-size:13px}
pre{background:var(--bg);border:1px solid var(--line);border-radius:8px;padding:12px;overflow:auto;font-size:12.5px;line-height:1.45;max-height:60vh;white-space:pre-wrap;word-break:break-word;margin:0}
ul{margin:6px 0;padding-left:20px}a{color:inherit}
</style></head><body><main>
<h1>$TITLE</h1>
<p class="sub">Status page from IceStore. It refreshes every 30 seconds.</p>
<div class="card"><h2>Status</h2>
HTML
if [ -z "$PROC" ] || pgrep -f "$PROC" >/dev/null 2>&1; then ok "$TITLE is running."; else warn "$TITLE is not running right now."; fi
checks
echo '</div>'
if [ -n "$HELP" ]; then printf '<div class="card"><h2>How it works</h2>%s</div>\n' "$HELP"; fi
if [ -n "$SETTINGS" ]; then
  echo '<div class="card"><h2>Settings</h2><p>Edit these in the ZimaOS Files app, then restart the app:</p><ul>'
  for f in $SETTINGS; do
    if [ -e "/config/$f" ]; then printf '<li><code>%s/%s</code></li>\n' "$HOSTDIR" "$f"
    else printf '<li><code>%s/%s</code> (not made yet)</li>\n' "$HOSTDIR" "$f"; fi
  done
  echo '</ul></div>'
fi
extra
log=
for f in $LOGS; do [ -s "$f" ] && { log=$f; break; }; done
echo '<div class="card"><h2>Latest log</h2>'
if [ -n "$log" ]; then
  printf '<p class="sub" style="margin:0 0 8px">The last 150 lines of <code>%s</code>, newest at the bottom.</p><pre>' "${log/#\/config/$HOSTDIR}"
  tail -n 150 "$log" | mask | esc
  echo '</pre>'
else
  echo '<p>No log yet. The app log in ZimaOS shows everything since the last start.</p>'
fi
echo '</div></main></body></html>'
