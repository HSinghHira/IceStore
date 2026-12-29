---
site: https://fileflows.com/
source: https://github.com/revenz/FileFlows
screenshots: [Dashboard, Flow editor, Reporting]
keywords: [fileflows, transcoding, ffmpeg, video converter, automation, media, tdarr]
variables:
  - name: TempPathHost
    group: Server
    default: ""
    description: >-
      The host path of the temp folder, for processing nodes on
      other machines.
---

# FileFlows

FileFlows processes files automatically. You draw a flow, like convert video to H.265, remove extra audio tracks or rename, and FileFlows runs every new file in your libraries through it.

## Features

- Flows you draw with blocks
- Video audio image and comic conversion
- Watches libraries for new files
- Ready-made flow templates
- Extra processing nodes on other machines

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7971.
2. Make a library that points at a folder in /media.
3. Add a flow from a template and turn it on.

## Before you install

Your /DATA/Media folder is shared with the app as /media. Flows change real files. Try one on a copy first. The page has no login until you turn one on under Settings.
