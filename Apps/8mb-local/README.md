---
source: https://github.com/JMS1717/8mb.local
screenshots: [Compress a video, Queue, History]
keywords: [video compressor, FFmpeg, Discord, 8mb, HandBrake, transcode, AV1, NVENC]
variables:
  - name: AUTH_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      Set to true to ask for a user name and password.
  - name: AUTH_USER
    group: Sign-in
    default: "admin"
    description: >-
      The sign-in user name.
  - name: AUTH_PASS
    group: Sign-in
    default: ""
    description: >-
      The sign-in password.
  - name: WORKER_CONCURRENCY
    group: Performance
    default: "auto"
    description: >-
      How many videos to compress at once, or auto.
  - name: MEDIA_STORAGE
    group: Performance
    default: "auto"
    description: >-
      Where uploads wait: auto, memory or disk.
  - name: MEDIA_MEMORY_LIMIT_GB
    group: Performance
    default: "10"
    description: >-
      The most memory uploads may use, in GB.
  - name: NVIDIA_DRIVER_CAPABILITIES
    group: Hardware
    default: ""
    description: >-
      Set to compute,video,utility to use an NVIDIA card.
  - name: CORS_ALLOW_ORIGINS
    group: Network
    default: ""
    description: >-
      Other sites allowed to call the API, comma separated.
---

# 8mb.local

8mb.local is a self-hosted video compressor. Drop in a video, pick a target size, and it works out the bitrate and compresses the video with FFmpeg to fit, with live progress. It can use NVIDIA, Intel or AMD hardware encoders, or the CPU, with H.264, HEVC and AV1. Finished files are deleted after a while.

## Features

- Compress to an exact file size
- H.264, HEVC and AV1
- NVIDIA, Intel and AMD hardware encoding, or CPU
- Live progress, queue and history
- Trim, resize and advanced encoder options
- REST API

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8701.
2. Drop a video in and choose the target size.
3. Press Compress and download the result.

## Before you install

8mb.local has no sign-in by default. Set AUTH_ENABLED to true and AUTH_PASS in the app settings to add one. Finished videos are deleted after FILE_RETENTION_HOURS. More settings are in the Variables tab; add them in the app settings.
