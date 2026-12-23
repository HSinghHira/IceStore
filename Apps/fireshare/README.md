---
site: https://github.com/fireshare-app/fireshare
source: https://github.com/fireshare-app/fireshare
screenshots: [Library, Editor, Clip the stream, Folders by game]
keywords: [video sharing, game clips, clips, streamable, medal, videos, share links]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DOMAIN
    group: Web
    default: ""
    description: >-
      The domain your links use, like clips.example.com.
  - name: MINUTES_BETWEEN_VIDEO_SCANS
    group: Library
    default: "5"
    description: >-
      How often to look for new videos.
  - name: ENABLE_TRANSCODING
    group: Video
    default: "false"
    description: >-
      true makes smaller copies of each video.
  - name: TRANSCODE_GPU
    group: Video
    default: "false"
    description: >-
      true uses an NVIDIA card for transcoding.
  - name: ALLOW_PUBLIC_UPLOAD
    group: Access
    default: "false"
    description: >-
      true lets people who are not signed in upload.
  - name: SECURE_COOKIES
    group: Security
    default: "false"
    description: >-
      true when you open Fireshare through HTTPS.
  - name: STEAMGRIDDB_API_KEY
    group: Games
    default: ""
    description: >-
      A SteamGridDB key, for game art.
---

# Fireshare

Fireshare is a home for your game clips and short videos. Drop them in a folder, and Fireshare makes a page for each one with a link you can share, plus a feed and a trimmer.

## Features

- A link for every clip, with a good preview in chats
- Public and private videos
- Trim and edit clips in the browser
- Game names and art from SteamGridDB
- Optional transcoding for smaller files
- Uploads from the web page

## How to use

1. Put clips in /DATA/Media/Videos/Fireshare, or upload them.
2. Open Fireshare and sign in as admin.
3. Copy a clip link and share it.

## Before you install

Type your own admin password in `ADMIN_PASSWORD` first; empty means `admin`. Clips go in `/DATA/Media/Videos/Fireshare`.
