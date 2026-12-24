#!/bin/sh
# Writes the Goeland status page (index.html) for BusyBox httpd: the
# digests in /data/digests, newest first, and the end of the log.
DATA=$1
WWW=$2
esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }
{
  cat <<'EOH'
<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="refresh" content="60"><title>Goeland</title>
<style>body{font-family:system-ui,sans-serif;max-width:60rem;margin:2rem auto;padding:0 1rem;color:#222}
pre{background:#f4f4f4;padding:1rem;overflow:auto;font-size:.85rem}li{margin:.3rem 0}code{background:#f4f4f4;padding:0 .3rem}</style>
</head><body><h1>Goeland</h1>
<p>Goeland turns RSS and Atom feeds into email digests or HTML files on a schedule.
It has no settings page: edit <code>config.toml</code> in the app's data folder
(Files app: <code>AppData/goeland/data/config.toml</code>) and restart the app.
See the <a href="https://github.com/slurdge/goeland#usage">Goeland guide</a> for sources, filters and pipes.</p>
<h2>Digests written as HTML files</h2><ul>
EOH
  n=0
  for f in $(ls -t "$DATA/digests" 2>/dev/null | head -n 100 | sed 's/ /%20/g'); do
    name=$(printf '%s' "$f" | sed 's/%20/ /g')
    printf '<li><a href="digests/%s">%s</a></li>\n' "$f" "$(printf '%s' "$name" | esc)"
    n=$((n+1))
  done
  [ "$n" -eq 0 ] && echo '<li>None yet. Pipes with destination = "htmlfile" write here.</li>'
  echo '</ul><h2>Log (last 60 lines)</h2><pre>'
  tail -n 60 "$DATA/goeland.log" 2>/dev/null | esc
  echo '</pre></body></html>'
} > "$WWW/index.html.tmp" && mv "$WWW/index.html.tmp" "$WWW/index.html"
