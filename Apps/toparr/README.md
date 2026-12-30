---
site: https://github.com/ajthom90/toparr
source: https://github.com/ajthom90/toparr
screenshots: [Dashboard]
keywords: [GPU, Intel, intel_gpu_top, monitoring, transcoding, Quick Sync, Plex, Jellyfin]
---

# Toparr

Toparr shows what your Intel graphics chip is doing, live in a web page. It wraps intel_gpu_top with gauges for use, clock speed and power, a five minute history for each engine, and a list of the programs using the GPU right now, such as Plex, Jellyfin or Tdarr transcodes. Handy to check that hardware transcoding really works.

## Features

- Live use of the render, video, blitter and video enhance engines
- Clock speed and power gauges
- Five minute history charts
- Programs using the GPU, matched to their process
- Integrated Intel GPUs and Arc A and B series cards
- Updates every second

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8615 in your browser.
2. Start a video that transcodes in Plex, Jellyfin or Emby.
3. Watch the Video engine and Active Clients on the dashboard.

## Before you install

Toparr works only with Intel graphics. It needs /dev/dri and extra rights to read the GPU counters.
