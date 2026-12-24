---
site: https://github.com/timvisee/send
source: https://github.com/timvisee/send
keywords: [file sharing, encrypted, send files, share links, transfer, Firefox Send, WeTransfer, Dropbox Transfer]
services:
  - { name: Send, path: /, icon: globe }
variables:
  - name: MAX_FILE_SIZE
    group: Limits
    default: "2147483648"
    description: >-
      Largest upload, in bytes. The default is 2 GB.
  - name: MAX_EXPIRE_SECONDS
    group: Limits
    default: "604800"
    description: >-
      Longest time a link may live, in seconds. The default is 7 days.
  - name: MAX_DOWNLOADS
    group: Limits
    default: "100"
    description: >-
      Highest download limit people can pick.
  - name: MAX_FILES_PER_ARCHIVE
    group: Limits
    default: "64"
    description: >-
      Most files in one upload.
  - name: EXPIRE_TIMES_SECONDS
    group: Limits
    default: "300,3600,86400,604800"
    description: >-
      Expiry choices shown on the page, in seconds, separated by commas.
  - name: DEFAULT_EXPIRE_SECONDS
    group: Limits
    default: "86400"
    description: >-
      Expiry picked at first, in seconds.
  - name: DOWNLOAD_COUNTS
    group: Limits
    default: "1,2,3,4,5,20,50,100"
    description: >-
      Download limit choices shown on the page, separated by commas.
  - name: DEFAULT_DOWNLOADS
    group: Limits
    default: "1"
    description: >-
      Download limit picked at first.
  - name: BASE_URL
    group: Server
    default: ""
    description: >-
      The HTTPS address people use, like https://send.example.com. Leave it
      out to use the browser's address.
  - name: SEND_FOOTER_DMCA_URL
    group: Server
    default: ""
    description: >-
      A link to a contact page for takedown requests, shown in the footer.
  - name: UI_COLOR_PRIMARY
    group: Look
    default: "#0a84ff"
    description: >-
      Main color of the page.
  - name: UI_COLOR_ACCENT
    group: Look
    default: "#003eaa"
    description: >-
      Accent color, used when you hover.
  - name: CUSTOM_FOOTER_TEXT
    group: Look
    default: ""
    description: >-
      Your own footer text.
  - name: CUSTOM_FOOTER_URL
    group: Look
    default: ""
    description: >-
      Link for your own footer.
---

# Send

Send is a simple, private way to share files. Files are encrypted in your browser before they are uploaded, and the link you share holds the key. Each link expires after the time or number of downloads you pick, and you can add a password. This is the community fork of Firefox Send, with Redis inside the container.

## Features

- End-to-end encryption in the browser; the server never sees your files
- Links expire after a time or a number of downloads
- Optional password on a link
- Several files at once, sent as one archive
- Change the limits, colors and footer with settings
- Redis built in; files are kept in the data folder

## How to use

1. Open Send on a secure address (see Before you install).
2. Drop files on the page, pick when the link expires and add a password if you like.
3. Copy the link and send it. It stops working after the time or downloads you picked.

## Before you install

**Send needs HTTPS.** It encrypts files in your browser, and browsers only allow that on `https://` pages or on `localhost`. Opening `http://[ZIMAOS-IP-ADDRESS]:7567` shows the page, but uploads fail. Put a reverse proxy such as Nginx Proxy Manager or Traefik in front of port 7567 with your domain and an SSL certificate, and use `https://your-domain`. Share links follow the address in your browser. Anyone who can open the page can upload, so keep it inside your network or behind the proxy's access list. Limits, colors and the footer are optional settings in the Variables tab.
