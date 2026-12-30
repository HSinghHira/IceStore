---
source: https://github.com/lunarr-app/lunarr-go
screenshots: [Movies, Movie page, Shows, Libraries]
keywords: [media server, streaming, movies, TV shows, Plex, Jellyfin, HLS, Emby]
---

# Lunarr

Lunarr is a small media server for your movie and TV files. Add a library folder, scan it, and Lunarr fetches posters and details and streams to the browser with on-the-fly HLS, or to its Android, iPhone and TV apps. Each person gets an account with their own watch progress.

## Features

- Movie and TV libraries with posters and details
- HLS streaming with transcoding
- Apps for Android, iPhone and TV
- Accounts with watch progress
- Admin controls for sign-ups
- SQLite, no extra database

## How to use

1. Set ORIGIN in the app settings to http://[ZIMAOS-IP-ADDRESS]:8737 with your own IP address.
2. Open http://[ZIMAOS-IP-ADDRESS]:8737 and make the first admin account.
3. Add a library with a folder under /media and run a scan.

## Before you install

Before you install: set ORIGIN to the address you open the app at, with your ZimaOS IP in place of [ZIMAOS-IP-ADDRESS]. Sign-in fails without it. The first account becomes the admin. Later sign-ups are off unless the admin turns them on.
