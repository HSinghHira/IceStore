---
site: https://hishtory.dev/
source: https://github.com/linuxserver/docker-hishtory-server
keywords: [shell history, bash, zsh, fish, terminal, sync, hishtory, developer tools]
variables:
  - name: HISHTORY_POSTGRES_DB
    group: Database
    default: ""
    description: >-
      A PostgreSQL connection address to use instead of SQLite. Do not set
      it with HISHTORY_SQLITE_DB.
---

# hiSHtory Server

hiSHtory is a better shell history. It saves each command with its folder, exit code, run time and machine, lets you search it all in a fast text interface, and syncs it, end-to-end encrypted, between your computers. This app is the sync server, so your history goes to your home server instead of hiSHtory's.

## Features

- Self-hosted sync for hiSHtory
- History is encrypted on each computer before it is sent
- Works for bash, zsh and fish
- Stores everything in one SQLite file

## How to use

1. Install hiSHtory on your computer from hishtory.dev.
2. Add export HISHTORY_SERVER=http://[ZIMAOS-IP-ADDRESS]:8520 to your shell start file.
3. Run hishtory init, and do the same on each computer with the same secret key.

## Before you install

This is the server only. There is no web page to open. On each computer, set HISHTORY_SERVER to http://[ZIMAOS-IP-ADDRESS]:8520 before you run hishtory init.
