---
site: https://www.directorylister.com
source: https://github.com/DirectoryLister/DirectoryLister
screenshots: [File list]
keywords: [file browser, directory listing, file index, downloads, file sharing, open directory, web index]
variables:
  - name: APP_LANGUAGE
    group: Display
    default: en
    description: >-
      The page language, like en, de, fr or es.
  - name: HOME_TEXT
    group: Display
    default: ""
    description: >-
      The text of the first link in the path at the top. Empty shows a home
      icon.
  - name: META_DESCRIPTION
    group: Display
    default: Yet another directory listing, powered by Directory Lister.
    description: >-
      The page description search engines and link previews show.
  - name: DATE_FORMAT
    group: Display
    default: Y-m-d H:i:s
    description: >-
      How file dates are written, in PHP date format.
  - name: SORT_ORDER
    group: Display
    default: type
    description: >-
      How files are sorted: type, natural, name, accessed, changed or
      modified.
  - name: REVERSE_SORT
    group: Display
    default: "false"
    description: >-
      Set to true to turn the sort order around.
  - name: DISPLAY_READMES
    group: Display
    default: "true"
    description: >-
      Set to false so README files are not shown under the list.
  - name: READMES_FIRST
    group: Display
    default: "false"
    description: >-
      Set to true to show README files above the list instead.
  - name: HIDE_DOT_FILES
    group: Hidden files
    default: "true"
    description: >-
      Set to false to show files and folders whose names start with a dot.
  - name: HIDE_VCS_FILES
    group: Hidden files
    default: "true"
    description: >-
      Set to false to show .git and other version control folders.
  - name: HIDDEN_FILES_LIST
    group: Hidden files
    default: .hidden
    description: >-
      A file in the shared folder that lists more names to hide, one per
      line.
  - name: ZIP_DOWNLOADS
    group: Downloads
    default: "true"
    description: >-
      Set to false to turn off downloading folders as a zip.
  - name: ZIP_COMPRESS
    group: Downloads
    default: "false"
    description: >-
      Set to true to compress zip downloads. Smaller files, slower and more
      work for your server.
  - name: MAX_HASH_SIZE
    group: Downloads
    default: "1000000000"
    description: >-
      File hashes are only worked out for files up to this many bytes.
  - name: CACHE_LIFETIME
    group: Server
    default: "3600"
    description: >-
      How many seconds a folder listing is kept before it is read again.
  - name: APP_DEBUG
    group: Server
    default: "false"
    description: >-
      Set to true to show error details on the page.
---

# Directory Lister

Directory Lister turns a folder on your server into a clean web page. People on your network can look through the folders, search, read README files and download files or whole folders as a zip. It only reads the folder; nothing can be uploaded or changed.

## Features

- A fast, tidy list of folders and files
- Search across every folder
- README files shown under the list
- Download whole folders as a zip
- File hashes (MD5, SHA-1, SHA-256) for checking downloads
- Light and dark theme, many languages

## How to use

1. Put files in `/DATA/AppData/directory-lister/files` with the Files app, or point the app at another folder in the app settings.
2. Open Directory Lister from your dashboard.
3. Click a folder to open it, or a file to download it.

## Before you install

The shared folder starts as `/DATA/AppData/directory-lister/files`. To list another folder, like `/DATA/Media`, change the `/data` volume in the app settings; it is mounted read only. Anyone who can reach port 7342 can see and download everything in that folder and has no sign-in, so don't share private files. The image is amd64 only. Every other setting is optional and listed in the Variables tab; add one in the app settings to change it.
