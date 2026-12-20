---
site: https://www.pictshare.net
source: https://github.com/HaschekSolutions/pictshare
keywords: [image hosting, file sharing, short links, uploads, Imgur]
variables:
  - name: URL
    group: Server
    default: ""
    description: >-
      The address put in front of share links, ending in /, like
      http://192.168.1.20:7317/. Leave it out to use the address you open it with.
  - name: UPLOAD_CODE
    group: Uploads
    default: ""
    description: >-
      A code people must give to upload. Leave it out to let anyone who can
      open the page upload.
  - name: UPLOAD_FORM_LOCATION
    group: Uploads
    default: ""
    description: >-
      Show the upload form only at this path, like /secret/upload.
  - name: ALLOWED_SUBNET
    group: Uploads
    default: ""
    description: >-
      Addresses allowed to upload and open the admin page, like 192.168.1.0/24.
  - name: CONTENTCONTROLLERS
    group: Uploads
    default: ""
    description: >-
      Kinds of uploads to allow, like IMAGE or IMAGE,VIDEO. Leave it out for all.
  - name: LOG_UPLOADER
    group: Uploads
    default: "false"
    description: >-
      Set to true to log the address of every uploader.
  - name: ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      A password for the admin page at /admin. Leave it out to keep it off.
  - name: MASTER_DELETE_CODE
    group: Admin
    default: ""
    description: >-
      A code that deletes any upload when added to its link.
  - name: MASTER_DELETE_IP
    group: Admin
    default: ""
    description: >-
      Addresses that can delete any upload without a code.
  - name: JPEG_COMPRESSION
    group: Pictures
    default: "90"
    description: >-
      JPEG quality from 0 to 100.
  - name: PNG_COMPRESSION
    group: Pictures
    default: "6"
    description: >-
      PNG compression from 0 to 9. It never changes the quality.
  - name: ALWAYS_WEBP
    group: Pictures
    default: "false"
    description: >-
      Set to true to serve JPGs as WebP to browsers that can show it.
  - name: MAX_RESIZED_IMAGES
    group: Pictures
    default: "-1"
    description: >-
      Most resized copies kept per file. -1 means no limit.
  - name: ALLOW_BLOATING
    group: Pictures
    default: "true"
    description: >-
      Set to false so pictures are never made bigger than the original.
  - name: CORS_ALLOW_ORIGIN
    group: Server
    default: ""
    description: >-
      Lets other sites use your files in a canvas, like * or https://your.app.
  - name: TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      The address of your reverse proxy, if you use one.
  - name: SHOW_ERRORS
    group: Logs
    default: "false"
    description: >-
      Set to true to show upload errors on the page.
---

# PictShare

PictShare is a small hosting service for pictures, videos, GIFs, audio and text. Drop a file on the page and get a short link. Change the link to resize, rotate or filter a picture on the fly.

## Features

- Upload from the web page or the API; no database needed
- Resize, rotate and filter pictures and videos just by changing the link
- GIFs turned into small MP4 files, JPG and PNG served as WebP
- Location and camera data removed from photos
- Albums, text and Markdown pages, and short links
- A delete code for every upload, plus an optional upload code

## How to use

1. Open the app and drop a picture on the page.
2. Copy the link it gives you and share it.
3. Add `/800x600/` before the file name in a link to get a smaller copy.

## Before you install

Nothing needs to be set first. Open `http://[ZIMAOS-IP-ADDRESS]:7317` and upload. Anyone who can open the page can upload, so add `UPLOAD_CODE` (or `ALLOWED_SUBNET`) in the app settings if others can reach it. Share links use the address you opened the page with; set `URL` for a fixed one, like a domain behind your reverse proxy. Uploads are kept in `/DATA/AppData/pictshare/data`. The admin page, picture quality and the other settings are in the Variables tab and are added in the app settings. The [link modifiers](https://github.com/HaschekSolutions/pictshare/blob/master/rtfm/MODIFIERS.md) list every resize and filter option.
