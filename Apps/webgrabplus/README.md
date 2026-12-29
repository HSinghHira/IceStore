---
site: http://www.webgrabplus.com/
source: https://github.com/linuxserver/docker-webgrabplus
keywords: [epg, tv guide, xmltv, iptv, jellyfin, plex, tvheadend, live tv]
---

# WebGrab+Plus

WebGrab+Plus downloads TV guide listings (EPG) from hundreds of TV websites and writes one XMLTV file, guide.xml. Jellyfin, Plex, Emby, TVHeadend, Threadfin and IPTV players read it to show what is on. It runs every night, and this app also serves guide.xml on its port, so TV apps can load it from a web address. A small status page from IceStore shows whether it runs, what is left to set up and the end of its log.

## Features

- Hundreds of TV guide sites
- One XMLTV file for all your channels
- Runs every night at 03:02
- guide.xml served on the app port
- Status page with the last grab

## How to use

1. Install the app.
2. In /DATA/AppData/webgrabplus/config/WebGrab++.config.xml, replace the example channel with your channels. The siteini.pack folder lists every site.
3. Wait for the nightly grab, or run docker exec webgrabplus /app/update.sh in a terminal.
4. In your TV app, add http://[ZIMAOS-IP-ADDRESS]:8552/guide.xml as the guide (XMLTV) address.

## Before you install

Pick your channels in /DATA/AppData/webgrabplus/config/WebGrab++.config.xml after install. Your TV app can load the guide from http://[ZIMAOS-IP-ADDRESS]:8552/guide.xml (replace [ZIMAOS-IP-ADDRESS] with your ZimaOS address).
