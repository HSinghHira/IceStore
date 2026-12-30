---
source: https://github.com/austinclamon/dropoff
screenshots: [Upload page, Link ready, Shared files, Upload received]
keywords: [file drop, file upload, file transfer, WeTransfer, send files, share files]
variables:
  - name: BRAND_NAME
    group: Look
    default: "Dropoff"
    description: >-
      Your name, shown in the header, page titles and emails.
  - name: BRAND_COLOR
    group: Look
    default: "#2563EB"
    description: >-
      The color of buttons and highlights.
  - name: LOGO_URL
    group: Look
    default: ""
    description: >-
      Your logo for the header and emails.
  - name: MAX_UPLOAD_SIZE
    group: Limits
    default: "10GB"
    description: >-
      The largest upload, all files together.
  - name: MAX_FILES_PER_UPLOAD
    group: Limits
    default: "1000"
    description: >-
      The most files in one upload. 0 means no limit.
  - name: MAX_TOTAL_SIZE
    group: Limits
    default: "100GB"
    description: >-
      The most space Dropoff will use. 0 means no limit.
  - name: EXPIRY_OPTIONS
    group: Links
    default: "1h,1d,7d,30d"
    description: >-
      How long a link can last.
  - name: DEFAULT_EXPIRY
    group: Links
    default: "7d"
    description: >-
      The expiry picked to start.
  - name: DOWNLOAD_LIMIT_OPTIONS
    group: Links
    default: "1,5,10"
    description: >-
      How many downloads a link can allow. Add 0 to offer
      Unlimited.
  - name: PUBLIC_LINKS
    group: Links
    default: "true"
    description: >-
      Set to false so uploaders do not get a link.
  - name: TRUSTED_PROXY
    group: Network
    default: "false"
    description: >-
      Set to true behind Cloudflare or a reverse proxy.
  - name: MALWARE_CHECK
    group: Safety
    default: "false"
    description: >-
      Set to true to check uploads against a list of known
      malware.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Your mail server's port.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Your mail server login.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Your mail server password.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      Who emails come from.
  - name: NOTIFY_EMAILS
    group: Email
    default: ""
    description: >-
      Who gets emails about uploads, comma separated.
---

# Dropoff

Dropoff is a simple file drop. People open your upload page, add files of any size and get a link that expires. Uploads land as plain folders on your server, so you can open them in the Files app. You choose how long links last, how many downloads they allow, your brand name and color, and an optional upload password.

## Features

- Large uploads, many files at once, with resume
- Links that expire and download limits
- Plain folders on disk, no database
- Your own name, color, logo and footer
- Optional upload password, malware check and email alerts

## How to use

1. Set BASE_URL to http://[ZIMAOS-IP-ADDRESS]:8629 with your ZimaOS IP address before you install.
2. Open http://[ZIMAOS-IP-ADDRESS]:8629 in your browser.
3. Drop files on the page and copy the link you get.

## Before you install

Before you install, change BASE_URL: put your ZimaOS IP address in place of [ZIMAOS-IP-ADDRESS], or your own domain. Anyone who can open the page can upload. Set UPLOAD_PASSWORD if you want to stop that. More settings are in the Variables tab; add them in the app settings.
