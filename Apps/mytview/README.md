---
source: https://github.com/mytview/mytview-server
screenshots: [Library]
keywords: [video player, yt-dlp, YouTube archive, Tube Archivist, Jellyfin, media server, nfo, streaming]
variables:
  - name: ALLOW_SIGNUP
    group: Accounts
    default: "invite"
    description: >-
      invite needs an invite link after the first account. all
      lets anyone sign up. off stops sign-ups.
  - name: ALLOW_INVITES
    group: Accounts
    default: "owner"
    description: >-
      Who may make invite links: owner or all.
  - name: SCAN_INTERVAL
    group: Library
    default: "5"
    description: >-
      Minutes between library rescans. 0 scans only on start.
  - name: TRANSCODE_HWACCEL
    group: Library
    default: "0"
    description: >-
      1 uses Intel VAAPI for transcodes. Needs /dev/dri.
  - name: ORIGIN
    group: Network
    default: ""
    description: >-
      Only behind a reverse proxy: your outside address, like
      https://mytview.example.com.
---

# MytView

MytView plays the video files you keep on your server, using the metadata next to them, like yt-dlp .info.json files or Kodi and Emby .nfo files for series and movies. Watch in any browser or the apps, pick up where you left off, and share a single video with a link. The first account is the owner and invites the rest.

## Features

- Uses .info.json and .nfo metadata
- Channels, series and movies
- Watch progress per person
- Live transcoding when needed
- Share links with expiry
- Invite-only accounts

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8751 and sign up. The first account is the owner.
2. Wait for the first scan of /media.
3. Invite others from your account menu.

## Before you install

More settings are in the Variables tab; add them in the app settings.
