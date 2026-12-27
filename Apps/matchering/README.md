---
site: https://sergree.github.io/matchering/
source: https://github.com/sergree/matchering-web
keywords: [audio mastering, mastering, music production, reference track, audio, LANDR]
variables:
  - name: MGW_MAX_FILES
    group: Limits
    default: "40"
    description: >-
      Most files in one job, mixes and references together.
  - name: MGW_MAX_UPLOAD_MB
    group: Limits
    default: "256"
    description: >-
      Largest file you can upload, in MB.
  - name: MGW_MAX_LENGTH_SEC
    group: Limits
    default: "900"
    description: >-
      Longest track, in seconds.
  - name: MGW_MAX_TOTAL_MB
    group: Limits
    default: "8192"
    description: >-
      Most MB of uploads in one job.
  - name: MGW_TTL_MIN
    group: Limits
    default: "60"
    description: >-
      Minutes before finished masters are deleted.
---

# Matchering

Matchering masters your music by matching it to a reference track with the sound you want. Drop your mix on one reel and a reference on the other, press Master and compare before and after; it matches loudness, frequency balance, stereo width and peaks for you.

## Features

- Automatic mastering that matches a reference track's loudness, tone and width
- A and B switch to compare the original and the master
- 16-bit and 24-bit WAV downloads at 44.1 kHz
- Master a whole album at once, with up to 40 files per job
- Takes WAV, FLAC and MP3
- Reference profiles you can save and reuse

## How to use

1. Open Matchering from the your dashboard.
2. Drop your mix on the left reel and a reference track on the right.
3. Press Master, compare A and B, then download your WAVs within the hour.

## Before you install

Matchering only answers on the address you give it: set `MGW_ALLOWED_HOST` to your ZimaOS address and port, like `192.168.1.10:7585`, before you install, and open it at that same address. It has no sign-in, so keep it on your home network. Mastering a pair of five-minute tracks takes about 1.5 GB of memory. The app starts in a few seconds.
