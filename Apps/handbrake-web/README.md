---
source: https://github.com/TheNickOfTime/handbrake-web
screenshots: [Queue, Dashboard]
keywords: [video converter, transcoding, encoding, HandBrake, video compression, media, Tdarr, Unmanic]
services:
  - { name: Web page, path: /, icon: globe }
---

# HandBrake Web

HandBrake Web puts HandBrake's video converter behind a web page, so a headless server can shrink and convert your videos. A server keeps the queue and a worker does the encoding with HandBrakeCLI; both are included. It is not made by the HandBrake team.

## Features

- Job queue in the browser, with progress for each job
- Make many jobs at once for a folder of videos
- Upload, rename and delete HandBrake presets
- Watchers that add jobs when new videos show up
- Add more workers on other machines for more speed

## How to use

1. In the HandBrake desktop app, export a preset to a `.json` file.
2. Open HandBrake Web from your dashboard and upload it under Presets.
3. Under Queue, make a job: pick a video in `/video`, a preset and where to save it.

## Before you install

Your videos are read from `/DATA/Media`, which the app sees as `/video`. If they are somewhere else, change that folder for both the server and the worker, and keep the path inside the same. The page is on `http://[ZIMAOS-IP-ADDRESS]:7507` and has no sign-in. Encoding is heavy work: the worker may use up to 4 CPU cores and 4 GB of memory. More workers on other machines can join with upstream's worker image, `SERVER_URL=http://[ZIMAOS-IP-ADDRESS]` and `SERVER_PORT=7507`. Upstream still calls the project early and under heavy development.
