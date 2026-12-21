---
source: https://github.com/silverbulletmd/silverbullet
keywords: [notes, note taking, markdown, knowledge base, wiki, Obsidian]
screenshots: [A note page, Workbench query builder, Graph of linked pages]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SB_DISABLE_SERVICE_WORKER
    group: Advanced
    default: ""
    description: >-
      Set true to turn off offline mode, which needs HTTPS
      outside localhost.
  - name: SB_URL_PREFIX
    group: Advanced
    default: ""
    description: >-
      Path prefix when served under a sub-path behind a
      reverse proxy, like /notes.
---

# SilverBullet

SilverBullet is a note-taking app for people who like to tinker. Your notes are plain Markdown files on your own server, linked together with wiki links, and you can query them like a database, add widgets, tables, boards and calendars, and extend everything with Space Lua scripts. It works offline in the browser and syncs when you are back online, and one server can hold several spaces for several people.

## Features

- Plain Markdown files with wiki links
- Query your notes like a database
- Tables, boards and calendars from your notes
- Extend with Space Lua and libraries
- Works offline in the browser
- Several spaces and users on one server

## How to use

1. Open the app and follow the setup wizard to make your admin account.
2. Make a page with Ctrl-K (Cmd-K on Mac).
3. Link pages with [[double brackets]].

## Before you install

Offline mode and some browser features need HTTPS. Over plain http on your network the editor works, but put a reverse proxy with HTTPS in front for the full app.
