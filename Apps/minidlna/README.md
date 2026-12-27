---
site: https://sourceforge.net/projects/minidlna/
source: https://github.com/vladgh/docker_base_images/tree/main/minidlna
keywords: [minidlna, readymedia, dlna, upnp, media server, smart tv]
---

# MiniDLNA

MiniDLNA (ReadyMedia) shares your videos, music and pictures with DLNA and UPnP players such as smart TVs, game consoles and phone apps. It scans your folders and shows a small status page with the number of files.

## Features

- Shares video, music and pictures
- Works with smart TVs and consoles
- Watches folders for new files
- Status page
- Very light

## How to use

1. Put your media in /DATA/Media.
2. Open your TV's media app and pick ZimaOS.
3. Open http://[ZIMAOS-IP-ADDRESS]:8325 to see the status.

## Before you install

The app runs on the host network so TVs can find it. It shares /DATA/Media. The status page is at http://[ZIMAOS-IP-ADDRESS]:8325.
