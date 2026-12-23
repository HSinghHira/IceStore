---
site: https://github.com/hyeonsangjeon/youtube-dl-nas
source: https://github.com/hyeonsangjeon/youtube-dl-nas
screenshots: [Downloads, Downloads at night]
keywords: [youtube, yt-dlp, downloader, video, audio, subtitles, queue, nas]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: PROXY
    group: Downloads
    default: ""
    description: >-
      A proxy for yt-dlp, like socks5://192.168.1.2:1080.
  - name: YTDLP_COOKIES_FILE
    group: Downloads
    default: ""
    description: >-
      The path of a cookies.txt file inside the container, for sites that
      need a sign-in.
  - name: YTDLP_EXTRA_ARGS
    group: Downloads
    default: ""
    description: >-
      More yt-dlp options, written as on the command line.
  - name: YTDLP_AUTO_UPDATE
    group: Updates
    default: "true"
    description: >-
      Update yt-dlp when the app starts and on a timer.
  - name: YTDLP_UPDATE_INTERVAL
    group: Updates
    default: "3600"
    description: >-
      Seconds between yt-dlp update checks. At least 300.
  - name: YDLNAS_WEBHOOK_URL
    group: Notices
    default: ""
    description: >-
      A Discord, Slack, ntfy or Telegram link to tell you when downloads
      finish.
  - name: YDLNAS_STORAGE_WARNING_GB
    group: Storage
    default: "10"
    description: >-
      Warn when free space drops below this many GB. 0 turns it off.
  - name: YDLNAS_STORAGE_CRITICAL_GB
    group: Storage
    default: "2"
    description: >-
      Stop adding downloads below this many GB free. 0 turns it off.
  - name: UMASK
    group: Files
    default: "022"
    description: >-
      The file creation mask for new files.
---

# youtube-dl NAS

youtube-dl NAS is a web page for yt-dlp. Paste a link, pick video, audio or subtitles, and it downloads to your NAS in a queue that survives restarts, with a history of every file.

## Features

- A download queue that survives restarts
- Video, audio only or subtitles
- Files and history with search
- Collections and an MCP connector for AI tools
- Webhooks for Discord, Slack, ntfy and Telegram
- yt-dlp updates itself

## How to use

1. Open youtube-dl NAS and sign in with your user name and password.
2. Accept the terms of use.
3. Paste a link and add it to the queue.

## Before you install

Type a password in `MY_PW` before you install; you sign in with `MY_ID` and `MY_PW`. Downloads go to `/DATA/Downloads/youtube-dl`.
