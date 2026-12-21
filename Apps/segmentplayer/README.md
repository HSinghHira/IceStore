---
source: https://github.com/worph/SegmentPlayer
keywords: [video player, transcoding, streaming, videos, browser player]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SEGMENT_DURATION
    group: Streaming
    default: "4"
    description: >-
      Length of each video piece, in seconds.
  - name: PREFETCH_SEGMENTS
    group: Streaming
    default: "4"
    description: >-
      How many pieces are converted ahead of where you are.
---

# SegmentPlayer

SegmentPlayer streams the videos in your ZimaOS Media folder to any browser. Files that browsers can't play (HEVC, VP9, AV1, AC3, 10-bit) are converted a few seconds at a time while you watch, so seeking is instant and nothing is converted ahead of time.

## Features

- HLS streaming of your video files with no pre-conversion
- Live conversion of HEVC, VP9, AV1, AC3 and DTS, segment by segment
- Picks faster or better encoding from how busy the CPU is
- Switch audio tracks, and subtitles from inside the file
- Quality choice and live stats in the player

## How to use

1. Put videos in /DATA/Media on ZimaOS.
2. Open SegmentPlayer and pick a file.
3. Press play.

## Before you install

SegmentPlayer reads the videos in /DATA/Media and never changes them. Converted pieces go in its cache folder.

It has no password, so keep port 7046 on your home network.
