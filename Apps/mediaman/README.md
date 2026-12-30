---
source: https://github.com/MJWaters1985/MediaMan
screenshots: [Transcode queue]
keywords: [media manager, Jellyfin, rename, transcode, HDR, Dolby Vision, library, FileBot, Tdarr]
---

# MediaMan

MediaMan is a media manager for a Jellyfin or Emby library. It scans your library and proposes the right folder and file names, watches your download folder and copies new downloads into place under their Jellyfin name, and runs a transcode queue that shrinks files while keeping their resolution, HDR, Dolby Vision, every audio track and every subtitle.

## Features

- Scans a library and proposes Jellyfin-correct names, nothing moves until you approve
- Watches the finished downloads folder and copies or hardlinks new files into the library
- Transcode queue aimed at a VMAF quality target, checked before the original is replaced
- Keeps HDR10, HDR10+, Dolby Vision, audio tracks and subtitles
- Uses Jellyfin's own TMDb search, no TMDb account needed
- Optional web UI password

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8669 in your browser.
2. In Settings, connect your Jellyfin server and pick your library and downloads folders under /media.
3. Run a scan and approve the names it proposes.

## Before you install

MediaMan sees the folder /DATA/Media as /media. Change that folder in the app settings if your library is somewhere else. There is no password at first. Turn one on in Settings, Web UI password.
