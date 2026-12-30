---
source: https://github.com/kikootwo/ReadMeABook
screenshots: [Popular audiobooks, Search, My requests, Admin dashboard]
keywords: [audiobooks, requests, Audible, Audiobookshelf, Readarr, Prowlarr, Overseerr, arr]
---

# ReadMeABook

ReadMeABook is a request app for audiobooks, like Overseerr for books. People search Audible's catalog and ask for a book, an admin approves it, and ReadMeABook finds a release through Prowlarr, sends it to qBittorrent or SABnzbd, then copies, tags and files the finished book in your library for Audiobookshelf or Plex. It runs its own database inside the container.

## Features

- Requests with approval, from Audible's catalog
- Searches with Prowlarr, downloads with qBittorrent or SABnzbd
- Clean imports with tags and chapter merging
- Plex and Audiobookshelf sign-in
- Notifications by Apprise, Discord, ntfy and Pushover
- Bulk import of books you already have

## How to use

1. Set PUBLIC_URL in the app settings to http://[ZIMAOS-IP-ADDRESS]:8723 with your own IP address.
2. Open http://[ZIMAOS-IP-ADDRESS]:8723 and follow the setup steps. They make the admin account.
3. Connect Prowlarr, your download client and your library, then make a request.

## Before you install

Before you install: set PUBLIC_URL to the address you open the app at, and replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address. Your download client must see finished files at /DATA/Downloads, the same folder ReadMeABook uses.
