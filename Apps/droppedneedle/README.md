---
site: https://droppedneedle.com
source: https://github.com/DroppedNeedle/DroppedNeedle
screenshots: [Discover, Library]
keywords: [music, requests, Subsonic, Jellyfin, Lidarr, slskd, streaming, Navidrome]
variables:
  - name: SLSKD_DOWNLOADS_PATH
    group: Downloads
    default: ""
    description: >-
      Where slskd's completed downloads are, as seen inside
      DroppedNeedle (for example /data/slskd/complete).
  - name: TRUSTED_PROXY_IPS
    group: Server
    default: ""
    description: >-
      Reverse proxy addresses to trust
---

# DroppedNeedle

DroppedNeedle is a music server where everyone can find albums, request the ones you do not have and listen in the browser or in Subsonic and Jellyfin apps. It fetches requests through slskd, SABnzbd or NZBGet, files them in your library, imports the purchases you drop on it and suggests new music from ListenBrainz and Last.fm.

## Features

- Album requests downloaded through slskd, SABnzbd, NZBGet or Prowlarr
- Your own library, scanned and streamed in the browser
- OpenSubsonic and Jellyfin APIs for apps like Symfonium and Finamp
- Drop zone for Bandcamp and Qobuz purchases
- Recommendations from ListenBrainz, Last.fm and Jellyfin history
- A library for each person, with optional approval of their adds

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8594 in your browser.
2. Create the first admin account.
3. In the setup guide, add your music folder, such as /data/Media/Music.
4. Add your download client under Settings, Sources, then Test and Save.

## Before you install

Your whole /DATA folder is shared as /data, so /DATA/Media/Music is /data/Media/Music inside the app. Keep your library and your downloads on the same disk so imports move fast. More settings are in the Variables tab; add them in the app settings.
