#!/bin/bash
# IceStore status page for Red-DiscordBot (BusyBox httpd CGI). Read-only: it
# shows whether Red runs, what to set up and the end of Red's log. It takes no
# input. The start script writes /run/icestore/red.state.
STATE=/run/icestore/red.state
HOSTDIR=/DATA/AppData/red-discordbot/data
get() { sed -n "s/^$1=//p" "$STATE" 2>/dev/null | tail -n 1; }
esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }
# Hide anything that looks like a token before it reaches the page.
mask() { sed -E -e 's/[A-Za-z0-9_-]{23,28}\.[A-Za-z0-9_-]{6}\.[A-Za-z0-9_-]{27,}/********/g' \
  -e 's/(^|[^A-Za-z])((token|password|secret|api[_-]?key)["'"'"' ]*[=:]["'"'"' ]*)[^ &"'"'"',]+/\1\2********/Ig'; }
warn() { printf '<p class="warn">%s</p>\n' "$1"; }
ok() { printf '<p class="ok">%s</p>\n' "$1"; }

printf 'Content-Type: text/html; charset=utf-8\r\nCache-Control: no-store\r\n\r\n'
cat <<'HTML'
<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="refresh" content="30">
<title>Red-DiscordBot status</title>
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
ol,ul{margin:6px 0;padding-left:22px}a{color:inherit}
</style></head><body><main>
<h1>Red-DiscordBot</h1>
<p class="sub">Status page from IceStore. It refreshes every 30 seconds. Red itself is used from Discord.</p>
<div class="card"><h2>Status</h2>
HTML
running=$(get running); prefix=$(get prefix)
if pgrep -f "/opt/red/bin/redbot " >/dev/null 2>&1 || pgrep -f "bin/redbot " >/dev/null 2>&1; then
  ok "Red is running."
else
  case "$running" in
    waiting-token) warn "Red is waiting for a bot token." ;;
    shutdown) warn "Red was shut down from Discord. Restart the app in ZimaOS to start it again." ;;
    error) warn "Red stopped with an error (exit code $(get last_exit)). It tries again on its own; the log below says why." ;;
    *) warn "Red is not running right now." ;;
  esac
fi
if [ "$(get token)" = yes ]; then ok "A bot token is set in RED_TOKEN."
else warn "RED_TOKEN is not set. Put your Discord bot token there in the app settings and restart the app."; fi
if [ -n "$prefix" ]; then printf '<p>Command prefix: <code>%s</code> (so the help command is <code>%shelp</code>).</p>\n' "$(printf %s "$prefix" | esc)" "$(printf %s "${prefix%% *}" | esc)"; fi
echo '</div>'
cat <<'HTML'
<div class="card"><h2>Getting started</h2><ol>
<li>Make an application at <a href="https://discord.com/developers/applications" target="_blank" rel="noopener">discord.com/developers</a>, open <b>Bot</b>, click <b>Reset Token</b> and copy the token.</li>
<li>On the same page, turn on <b>Presence Intent</b>, <b>Server Members Intent</b> and <b>Message Content Intent</b>.</li>
<li>Put the token in <code>RED_TOKEN</code> in the app settings and restart the app.</li>
<li>When Red is running, its log below shows an <b>Invite URL</b>. Open it to add Red to your server.</li>
<li>In Discord, type your prefix and <code>help</code>, for example <code>!help</code>. Load more with <code>!load audio</code> or find cogs at <a href="https://index.discord.red" target="_blank" rel="noopener">index.discord.red</a>.</li>
</ol></div>
HTML
printf '<div class="card"><h2>Files</h2><p>Everything Red keeps is in <code>%s</code> (Files app): the instance in <code>red</code>, its log in <code>red/core/logs</code>.</p></div>\n' "$HOSTDIR"
log=
for f in /data/red/core/logs/latest.log /run/icestore/console.log; do [ -s "$f" ] && { log=$f; break; }; done
echo '<div class="card"><h2>Latest log</h2>'
if [ -n "$log" ]; then
  printf '<p class="sub" style="margin:0 0 8px">The last 150 lines of <code>%s</code>, newest at the bottom.</p><pre>' "${log/#\/data/$HOSTDIR}"
  tail -n 150 "$log" | mask | esc
  echo '</pre>'
else
  echo '<p>No log yet. The app log in ZimaOS shows everything since the last start.</p>'
fi
echo '</div></main></body></html>'
