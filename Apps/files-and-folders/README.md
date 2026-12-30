---
source: https://github.com/krocon/files-and-folders-tauri
screenshots: [Two panes, Tasks, File exists, Disk usage]
keywords: [file manager, Total Commander, dual pane, files, copy, Midnight Commander, browser, NAS]
variables:
  - name: FNF_EXCLUDE
    group: Folders
    default: ""
    description: >-
      Folders it never shows or touches, separated by commas.
  - name: FNF_ROOT
    group: Files
    default: "yes"
    description: >-
      yes works with files of every owner. no only with what PUID
      and PGID may use.
  - name: FNF_ALLOWED_HOSTS
    group: Network
    default: ""
    description: >-
      Only behind a reverse proxy: the names it answers to.
---

# Files and Folders

Files and Folders is a dual-pane file manager in the browser, like the classic commanders. Copy, move, rename and delete with progress, pausing and questions on conflicts, while jobs run on the server. Preview pictures and text, search, compare folders and use keyboard shortcuts for everything.

## Features

- Two panes side by side
- Copy, move and delete jobs with progress
- Pause and conflict questions
- Previews and thumbnails
- Search and folder compare
- Keyboard shortcuts

## How to use

1. Open the app log and find the CREDENTIALS box with the password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8756 and sign in with any name and that password.
3. Browse your files under /data/mnt.

## Before you install

Whoever has the password can change every file in /DATA. The password is in the CREDENTIALS box in the app log. More settings are in the Variables tab; add them in the app settings.
