---
screenshots: [Home]
site: https://tdarr.io/
keywords: [transcoding, video conversion, media library, ffmpeg, handbrake, compression]
services:
  - { name: Tdarr, path: /, icon: monitor }
variables:
  - name: nodeName
    group: Server
    default: ""
    description: >-
      The name the built-in worker node shows in the web app. Leave it out
      for a made-up name.
  - name: UMASK
    group: Server
    default: "002"
    description: >-
      File permission mask for files Tdarr writes. 002 lets your group write
      them too; 022 makes them read-only for others.
  - name: auth
    group: Sign-in
    default: "false"
    description: >-
      Set to true so the web app and the API ask for a login.
  - name: authSecretKey
    group: Sign-in
    default: ""
    description: >-
      A long random text of your own that Tdarr uses to sign logins. Set it
      when you turn auth on.
  - name: maxLogSizeMB
    group: Logs
    default: "10"
    description: >-
      The largest size, in MB, a log file may grow to before a new one is
      started.
  - name: cronPluginUpdate
    group: Plugins
    default: ""
    description: >-
      A cron schedule for updating the community plugins, like 0 3 * * * for
      every night at 3. Leave it out to keep the built-in schedule.
---

# Tdarr

Tdarr goes through your movies and shows and converts them to the formats you choose, for example H.264 to H.265 (HEVC), which often saves 40 to 50 percent of the space. It also checks files for damage and removes unwanted audio and subtitle tracks. A worker node is built in, and more computers can help as extra nodes.

## Features

- Rules per library for codecs, containers, languages and more
- Flows and plugins, with FFmpeg or HandBrake
- Health checks to find broken video files
- Scheduler for the hours Tdarr may work
- Folder watcher for new files from Sonarr and Radarr
- Library stats and search on hundreds of file details
- Extra nodes on other Windows, Linux or macOS computers

## How to use

1. Open Tdarr from your dashboard.
2. Go to Libraries and add one. Set Source to a folder under /DATA, like /DATA/Media/Movies, and Transcode cache to /temp.
3. Pick a flow or plugins that say how files should be converted.
4. Turn on the scan, then watch the workers on the Home tab.

## Before you install

Nothing needs to be set first. Tdarr has no login unless you turn on `auth` (Variables tab), so keep it on your home network. Your ZimaOS storage is shared at `/DATA`, so libraries can point at folders like `/DATA/Media/Movies`; use `/temp` as each library's transcode cache (it is `/DATA/AppData/tdarr/cache` on the box). Back up your media before letting Tdarr replace files. Nodes on other computers connect to the server at `[ZIMAOS-IP-ADDRESS]` port `7149`. Hardware transcoding is not set up, so workers use the CPU. The database and backups are in `/DATA/AppData/tdarr/server`. The first start takes about two minutes.
