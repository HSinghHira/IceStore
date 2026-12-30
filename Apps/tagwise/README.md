---
site: https://github.com/DeleONwd94/tagwise
source: https://github.com/DeleONwd94/tagwise
screenshots: [Review suggested tags, Home, Albums with missing tracks, Preview of new folders]
keywords: [music tagger, tags, organize, MusicBrainz, beets, MusicBrainz Picard, mp3tag, lyrics]
variables:
  - name: TAGWISE_COUNTRY
    group: Lookup
    default: "us"
    description: >-
      Country of the iTunes store used for lookups.
  - name: TAGWISE_HOSTS
    group: Server
    default: ""
    description: >-
      Host names allowed to open Tagwise
---

# Tagwise

Tagwise reads your music files, finds the right artist, album, title and track number online, and shows each suggested fix next to the current tags. After you approve, it copies or moves the songs into tidy artist and album folders with covers and lyrics. New music dropped in the Inbox is sorted by itself.

## Features

- Suggested tag fixes from Deezer, iTunes and MusicBrainz, next to the current tags
- Duplicates, low quality files and unreadable songs found for you
- Albums checked against the official track list, with missing tracks listed
- Preview of the new folders before anything is copied or moved
- Covers and lyrics, with undo and a trash folder
- Automatic inbox and a monthly library check

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8595 in your browser and create your account.
2. Choose /music as the main folder. Tagwise makes Inbox, Library and _Review folders inside it.
3. Drop new music in the Inbox folder, or point it at your existing library.
4. Click Analyze music, review the suggestions and organize.

## Before you install

Your /DATA/Media/Music folder is shared with Tagwise as /music. Analyzing only reads files. Nothing changes until you organize. More settings are in the Variables tab; add them in the app settings.
