---
site: https://github.com/NSL-SH/files
source: https://github.com/NSL-SH/files
keywords: [file manager, file browser, uploads, file explorer, FileBrowser, CasaOS Files]
variables:
  - name: TRASH_RETENTION_DAYS
    group: Trash
    default: "30"
    description: >-
      Empty trashed items older than this many days. 0 keeps them.
  - name: TRASH_MAX_GB
    group: Trash
    default: "0"
    description: >-
      Empty the oldest trashed items when the trash is bigger than this. 0 means
      no limit.
  - name: THUMB_CACHE_MB
    group: Limits
    default: "512"
    description: >-
      Size of the thumbnail cache.
  - name: UPLOAD_MAX_BYTES
    group: Limits
    default: "0"
    description: >-
      Largest single upload in bytes. 0 means no limit.
  - name: EDIT_MAX_BYTES
    group: Limits
    default: "2097152"
    description: >-
      Largest file the text editor opens.
  - name: SEARCH_MAX_DEPTH
    group: Limits
    default: "8"
    description: >-
      How many folders deep a search goes.
  - name: DIR_MODE
    group: Permissions
    default: "0775"
    description: >-
      Mode for new folders.
  - name: FILE_MODE
    group: Permissions
    default: "0664"
    description: >-
      Mode for new files.
---

# Files

Files is a small web file manager that looks like the CasaOS Files app. It shows your ZimaOS data folder in a grid or list, with previews, a text editor, resumable uploads, search and a trash. It is one tiny program with no database and no login.

## Features

- Grid and list views with thumbnails
- Resumable uploads of big files
- Image, video, audio, PDF and text previews
- Text editor
- Name search and a trash folder

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8367.
2. Browse Documents, Downloads, Media and AppData from the sidebar.
3. Drag files onto the page to upload them.

## Before you install

Files has no login. Anyone on your network who opens the page can see and change everything in /DATA, so keep it on your home network or put a login proxy in front of it.
