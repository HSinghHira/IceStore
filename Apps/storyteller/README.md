---
site: https://storyteller-platform.gitlab.io/storyteller/
source: https://gitlab.com/storyteller-platform/storyteller
keywords: [audiobooks, ebooks, read along, epub, whispersync, audiobook sync, Kindle]
variables:
  - name: STORYTELLER_SECRET_KEY
    group: Server
    default: ""
    description: >-
      Your own secret key. Blank uses the one made on the first start.
  - name: STORYTELLER_WORKER_THREADS
    group: Server
    default: ""
    description: >-
      Threads used for syncing books.
---

# Storyteller

Storyteller takes an ebook and its audiobook and lines them up sentence by sentence with speech recognition, making a read-along book (EPUB 3 with media overlays). Read and listen at the same time and switch between the two without losing your place, in the Storyteller apps for iPhone and Android or any reader that supports read-aloud EPUBs.

## Features

- Aligns ebooks with audiobooks automatically
- Makes EPUB 3 read-along books
- Web library with users and sharing
- Mobile apps for iOS and Android
- Runs speech recognition on your own box

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8383 and make the admin account.
2. Add a book with its EPUB and audiobook files.
3. Start the sync and wait. It takes a while on a CPU.
4. Download the read-along book or open it in the Storyteller app.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8383 right after installing. The first person to open it makes the admin account. Syncing a book uses a lot of processor time and can take hours without a graphics card.
