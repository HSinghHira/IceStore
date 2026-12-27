---
site: https://beets.io
source: https://github.com/beetbox/beets
keywords: [music, tags, musicbrainz, library, mp3, flac, album art]
---

# beets

beets sorts and tags your music collection. It matches your files against MusicBrainz, fixes tags, fetches album art and lyrics and renames everything into a tidy library. Its web plugin lets you browse and play the library in your browser.

## Features

- Matches albums against MusicBrainz and fixes tags
- Album art, lyrics, ReplayGain and many more plugins
- Renames and sorts files into one tidy library
- Search your library and play it in the browser
- Imports new music from your downloads folder

## How to use

1. Open beets from the your dashboard to browse your library.
2. Open a terminal for the beets container in ZimaOS.
3. Run beet import /downloads to sort new music into /music.
4. Edit config.yaml in /DATA/AppData/beets/config to add plugins.

## Before you install

beets is driven from the command line: open a terminal for the container and run `beet import /downloads`. The web page lets you browse and play what is in your library.
