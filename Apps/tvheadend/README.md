---
site: https://tvheadend.org/
source: https://github.com/linuxserver/docker-tvheadend
keywords: [tvheadend, live tv, dvb, iptv, pvr, dvr, sat>ip]
variables:
  - name: RUN_OPTS
    group: Advanced
    default: ""
    description: >-
      Extra options for tvheadend, like --satip_xml for SAT>IP servers.
---

# Tvheadend

Tvheadend is a TV streaming server and video recorder. It reads TV from tuner cards, SAT>IP boxes and IPTV lists, shows a TV guide and records shows, and streams live TV to Kodi, Plex, Jellyfin and phones.

## Features

- DVB-S, DVB-T, DVB-C, ATSC, SAT>IP and IPTV
- Electronic programme guide
- Scheduled and series recording
- Streams to Kodi, Jellyfin and other clients
- Many users with their own rights

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8243.
2. Follow the setup wizard: language, tuners and channel scan.
3. Make an admin user in the wizard.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8243 after installing and follow the setup wizard. Make an admin user in the wizard, because until then anyone on the network can change settings. A tuner card on the server has to be passed to the container in the app settings (devices: /dev/dvb).
