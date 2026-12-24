---
site: https://relaytv.app
source: https://github.com/mcgeezy/relaytv
screenshots: [TV and phone remote, TV idle screen, Phone remote, Library on a phone]
keywords: [tv, media player, remote control, jellyfin, plex, emby, iptv, youtube, queue, Chromecast, Kodi]
services:
  - { name: Web remote, path: /ui, icon: globe }
variables:
  - name: RELAYTV_API_TOKEN
    group: Access
    default: ""
    description: >-
      A token people must give before they can control playback. Browsing
      stays open. Leave it out so anyone on your network can use the remote.
  - name: RELAYTV_DEVICE_NAME
    group: Display
    default: ""
    description: >-
      Name shown on the TV and in the remote, like Living Room.
  - name: RELAYTV_DRM_CONNECTOR
    group: Display
    default: ""
    description: >-
      The screen output to use when the box has more than one, like HDMI-A-1
      or DP-2. Empty means the first connected one.
  - name: RELAYTV_MPV_HWDEC
    group: Display
    default: "auto-safe"
    description: >-
      Hardware video decoding: auto-safe, auto, drm or drm-copy.
  - name: RELAYTV_HEADLESS_REMOTE_RESOLUTION
    group: Display
    default: "1920x1080x24"
    description: >-
      Screen size of the virtual display in headless mode.
  - name: RELAYTV_CEC_ENABLED
    group: Display
    default: ""
    description: >-
      Set to 1 to control the TV over HDMI-CEC (power, input) and use the TV
      remote, when the box supports CEC.
  - name: RELAYTV_MDNS_ENABLED
    group: Network
    default: ""
    description: >-
      Set to 0 to stop announcing RelayTV on the network (mDNS), which other
      RelayTV boxes and Home Assistant use to find it.
  - name: RELAYTV_YTDLP_AUTO_UPDATE
    group: Web videos
    default: ""
    description: >-
      Set to 1 to keep yt-dlp, which plays links from video sites, up to date
      on its own.
---

# RelayTV

RelayTV plays video full screen on the TV plugged into your server and gives everyone a remote in their phone's browser. Browse Plex, Jellyfin and Emby, send web videos, watch live IPTV channels and build a shared queue. Guests scan the QR code on the TV to join.

## Features

- Plays on the TV connected to this box over HDMI, with sound
- Phone and desktop web remote, no account or app needed
- Plex, Jellyfin, Emby, Seerr requests and IPTV channels in one place
- Send links from YouTube and other sites, or upload a video
- Shared queue, idle screen with clock and weather, CEC TV control
- Home Assistant integration and an HTTP API

## How to use

1. Connect a TV or monitor to this box with HDMI before you install.
2. Open RelayTV (port 7525) on your phone or scan the QR code on the TV.
3. Link your libraries in Settings, then pick something to play.

## Before you install

**RelayTV is for a box with a TV or monitor plugged in.** It runs privileged on the host network so it can drive that screen, the GPU and the sound card, and takes over the screen while it runs. Open the remote at `http://[ZIMAOS-IP-ADDRESS]:7525/ui`. Without a screen, set `RELAYTV_MODE` to `headless`. Anyone on your network can control the player unless you set `RELAYTV_API_TOKEN`. More settings are in the Variables tab and are added in the app settings.
