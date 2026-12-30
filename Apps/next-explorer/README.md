---
source: https://github.com/vikramsoni2/nextExplorer
screenshots: [Grid view, Dark theme, Code editor]
keywords: [file explorer, file manager, file browser, file sharing, NAS, Finder, File Browser]
variables:
  - name: SESSION_SECRET
    group: Sign-in
    default: ""
    description: >-
      A long random text that keeps people signed in across
      restarts.
  - name: INTERNAL_URL
    group: Network
    default: ""
    description: >-
      Other addresses nextExplorer is also opened at, comma
      separated.
  - name: TRUST_PROXY
    group: Network
    default: ""
    description: >-
      Set when nextExplorer is behind a reverse proxy, like
      loopback,uniquelocal.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much it logs: trace, debug, info, warn or error.
---

# nextExplorer

nextExplorer is a modern file explorer for your server. Browse your folders in grid, list or column view, preview images, videos and PDFs, edit text and code in the browser, share files with links or guests, and search file names and contents. It has local users and groups, with optional OpenID Connect sign-in.

## Features

- Grid, list and column views with drag and drop and keyboard shortcuts
- Previews and players for images, videos and PDFs, with thumbnails
- Built-in editor for text and code
- Share links, guest access and Shared with me
- Fast search of file names and contents
- Local users and groups, with optional OpenID Connect

## How to use

1. Set PUBLIC_URL to http://[ZIMAOS-IP-ADDRESS]:8671 with your ZimaOS IP address before you install.
2. Open http://[ZIMAOS-IP-ADDRESS]:8671 in your browser.
3. Make the first admin account on the setup page.

## Before you install

Before you install, change PUBLIC_URL: put your ZimaOS IP address in place of [ZIMAOS-IP-ADDRESS]. nextExplorer can read and change everything in /DATA. Make the admin account right after you install. More settings are in the Variables tab; add them in the app settings.
