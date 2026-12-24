---
site: https://github.com/izderadicka/audioserve
source: https://github.com/izderadicka/audioserve
keywords: [audiobooks, audio player, podcasts, streaming, transcoding, m4b, Audiobookshelf, Booksonic]
services:
  - { name: Player, path: /, icon: globe }
variables:
  - name: AUDIOSERVE_SHARED_SECRET
    group: Sign-in
    default: ""
    description: >-
      The password typed in the player. Leave it out to use the one made on
      the first start (shown in the log). Use 14 or more characters.
  - name: AUDIOSERVE_TOKEN_VALIDITY_DAYS
    group: Sign-in
    default: "365"
    description: >-
      Days a device stays signed in.
  - name: AUDIOSERVE_LIMIT_RATE
    group: Sign-in
    default: ""
    description: >-
      Most requests per second the server answers, to slow down password
      guessing. Leave it out for no limit.
  - name: AUDIOSERVE_TRANSCODING_MAX_PARALLEL_PROCESSES
    group: Transcoding
    default: ""
    description: >-
      Most transcodings at once. The default is twice the number of CPU
      cores.
  - name: AUDIOSERVE_TRANSCODING_MAX_RUNTIME
    group: Transcoding
    default: "24"
    description: >-
      Hours one transcoding may run before it is stopped.
  - name: AUDIOSERVE_BEHIND_PROXY
    group: Server
    default: "false"
    description: >-
      Set to true when a reverse proxy is in front, so the log shows the
      real client address.
  - name: AUDIOSERVE_DISABLE_FOLDER_DOWNLOAD
    group: Features
    default: "false"
    description: >-
      Set to true to hide the button that downloads a whole book.
  - name: AUDIOSERVE_IGNORE_CHAPTERS_META
    group: Features
    default: "false"
    description: >-
      Set to true to play .m4b and similar files as one file instead of
      chapters.
  - name: AUDIOSERVE_ALLOW_SYMLINKS
    group: Features
    default: "false"
    description: >-
      Set to true to follow symbolic links in the audiobooks folder.
  - name: AUDIOSERVE_TIME_TO_FOLDER_END
    group: Features
    default: "10"
    description: >-
      Seconds before the end of a book at which it counts as finished.
---

# audioserve

audioserve serves audiobooks straight from your folders. There is no library to import: each folder is a book, and the web player shows the cover, the chapters and the text files next to them. It remembers where you stopped on every device, can shrink audio on the fly for slow connections, and splits big .m4b files into their chapters. It is made for one person or a family, with one shared secret instead of user accounts.

## Features

- Folders are books; covers, descriptions and chapters are picked up by themselves
- Remembers your position and syncs it between devices
- Transcodes to Opus, MP3 or AAC on the fly to save data
- .m4b and other single-file books are split into chapters
- Search, recently listened and playback speed in the web player
- Works with the audioserve Android app

## How to use

1. Put your audiobooks in `/DATA/Media/Audiobooks`, one folder per book.
2. Open the app's log and copy the SHARED SECRET from the box marked CREDENTIALS.
3. Open `http://[ZIMAOS-IP-ADDRESS]:7615` and type the shared secret.

## Before you install

audioserve reads books from `/DATA/Media/Audiobooks` (read only); add books there with the Files app. There are no user accounts: everyone who knows the shared secret can listen. The first start makes a random shared secret and shows it in the log, in the box marked CREDENTIALS; set `AUDIOSERVE_SHARED_SECRET` in the app settings to use your own. The image is amd64 only (upstream publishes no arm64 build).
