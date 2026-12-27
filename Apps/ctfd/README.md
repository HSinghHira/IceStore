---
site: https://ctfd.io/
source: https://github.com/CTFd/CTFd
screenshots: [Scoreboard]
keywords: [ctfd, capture the flag, ctf, security, hacking contest, training]
variables:
  - name: DATABASE_URL
    group: Database
    default: ""
    description: >-
      A MySQL or PostgreSQL address instead of the built-in SQLite.
  - name: REDIS_URL
    group: Database
    default: ""
    description: >-
      A Redis address for caching.
  - name: WORKERS
    group: Server
    default: "1"
    description: >-
      Web workers. Keep 1 with SQLite.
---

# CTFd

CTFd is the platform many capture-the-flag (CTF) security contests run on. Add challenges with flags, hints and files, let players or teams sign up, and follow the score board live. Themes and plugins change the look and add challenge types.

## Features

- Challenges with flags, hints and files
- Users or teams
- Live score board
- Themes and plugins
- Admin page with statistics

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8305.
2. Finish the setup page, which makes the admin account.
3. Add challenges in the admin page.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8305 right after installing and finish the setup, because the first person to open it makes the admin account.
