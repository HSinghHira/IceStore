---
site: https://github.com/HansDandle/LineDrive
source: https://github.com/HansDandle/LineDrive
screenshots: [Home, Program guide, Ask LineDrive]
keywords: [DVR, HDHomeRun, live TV, antenna, TV guide, recording, Plex DVR, Channels DVR]
---

# LineDrive

LineDrive is a self-hosted DVR for HDHomeRun tuners. It shows a real program guide for your area, records a show with one tap or every new episode of a series, and warns when you plan more recordings than you have tuners. Ask it in plain words what is on, watch live TV in the browser, and send recordings to Jellyfin, Plex or Sonarr.

## Features

- Program guide for over-the-air channels in the US and Canada
- One-tap and series recording with tuner checks
- Ask in plain words, like when is the next basketball game
- Live TV in the browser and on phones
- Several HDHomeRuns pooled as one set of tuners
- Hardware encoding, Jellyfin rescans and Sonarr updates

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8633 in your browser.
2. In Settings pick your HDHomeRun, which is found by itself, and type your ZIP or postal code.
3. Open the Guide and tap a show to record it.
4. Find your recordings in /DATA/Media/Recordings.

## Before you install

LineDrive uses the host network so it can find your HDHomeRun. Port 8633 must be free on your ZimaOS. The page has no sign-in. Keep it inside your home network.
