---
source: https://github.com/nbr23/youtube-dl-server
screenshots: [Download, Jobs history, Formats]
keywords: [youtube downloader, yt-dlp, video download, audio download, playlists, MeTube]
---

# youtube-dl-server

youtube-dl-server is a simple web page and REST API for yt-dlp. Paste a link from YouTube or any of the thousands of sites yt-dlp supports, pick a format, and the file is downloaded straight to a folder on your server.

## Features

- Download from YouTube and every site yt-dlp supports
- Video or audio only, with format profiles you can edit
- Playlists, with their own file name template
- Job list with progress, logs and retries
- REST API and a bookmarklet to send links from the browser
- Installs as an app on your phone (PWA)

## How to use

1. Open youtube-dl-server from the your dashboard.
2. Paste a video link, pick a format and click Download.
3. Find the file in /DATA/Downloads/youtube-dl-server with the Files app.

## Before you install

There is no login: anyone on your network can open the page and start downloads, so keep it off the internet or put a reverse proxy with sign-in in front. Downloads go to `/DATA/Downloads/youtube-dl-server`. Formats, file names and yt-dlp options are in `config.yml` in `/DATA/AppData/youtube-dl-server/config`, made on first start; restart the app after you change it. The app starts in a few seconds.
