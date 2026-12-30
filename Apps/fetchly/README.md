---
source: https://github.com/Gill-Bates/fetchly
screenshots: [Download, Sign-in, Cookies, System]
keywords: [downloader, YouTube, TikTok, Instagram, yt-dlp, video, audio, MeTube]
variables:
  - name: FETCHLY_BEHIND_HTTPS
    group: Network
    default: "0"
    description: >-
      Set 1 behind an https reverse proxy, so cookies are marked
      Secure.
  - name: LOG_LEVEL
    group: Other
    default: "info"
    description: >-
      info, debug, warning or error.
---

# fetchly

fetchly saves media from YouTube, TikTok, Instagram and Facebook. Paste a link, preview it, pick the format and quality, and follow the download live. Trim audio on a waveform, keep everything in a searchable library, and share files with a link. It has accounts and a login with bot protection.

## Features

- YouTube, TikTok, Instagram and Facebook
- Preview and pick a format
- Live download progress
- Audio trimming on a waveform
- Searchable library
- Accounts with sign-in

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8746 right after installing.
2. Make the admin account under Settings, Security.
3. Paste a link and pick a format.

## Before you install

Until you make the admin account, anyone who can reach the page can set it up. Do it right away. More settings are in the Variables tab; add them in the app settings.
