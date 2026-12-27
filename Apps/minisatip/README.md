---
site: https://minisatip.org/
source: https://github.com/linuxserver/docker-minisatip
keywords: [minisatip, sat>ip, dvb, tv tuner, satellite, iptv]
variables:
  - name: RUN_OPTS
    group: Advanced
    default: ""
    description: >-
      Extra options for minisatip, like -e to turn on its debug log.
---

# minisatip

minisatip turns the DVB tuners on your server into a SAT>IP server, so TV apps and TV sets on your network can watch satellite, cable or terrestrial TV from them. It has a small status web page.

## Features

- SAT>IP server for DVB-S2, DVB-T2 and DVB-C
- Shares tuners with many clients
- Status web page
- Works with Tvheadend, Kodi and SAT>IP TVs
- Very light

## How to use

1. Pass your tuner to the container in the app settings (devices: /dev/dvb).
2. Open http://[ZIMAOS-IP-ADDRESS]:8246 for the status page.
3. In your SAT>IP client, add the server by IP with RTSP port 8247.

## Before you install

Pass your tuner to the container in the app settings (devices: /dev/dvb). Automatic discovery does not work on the bridge network, so add the server in your client by its IP, with RTSP port 8247.
