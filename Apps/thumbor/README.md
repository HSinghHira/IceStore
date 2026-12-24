---
site: https://thumbor.org
source: https://github.com/thumbor/thumbor
keywords: [image resizing, thumbnails, image crop, image cdn, smart crop, imgproxy, Cloudinary, imgix]
services:
  - { name: Health check, path: /healthcheck, icon: check }
variables:
  - name: ALLOW_UNSAFE_URL
    group: Security
    default: "True"
    description: >-
      Set to False so only URLs signed with SECURITY_KEY work.
  - name: SECURITY_KEY
    group: Security
    default: "MY_SECURE_KEY"
    description: >-
      The secret used to sign image URLs. Set your own long random text
      before you turn ALLOW_UNSAFE_URL off.
  - name: ALLOWED_SOURCES
    group: Security
    default: "[]"
    description: >-
      Hosts Thumbor may fetch pictures from, as a Python list like
      ['example.com']. Empty allows every host.
  - name: QUALITY
    group: Images
    default: "80"
    description: >-
      JPEG quality of the pictures it makes, 0 to 100.
  - name: AUTO_WEBP
    group: Images
    default: "False"
    description: >-
      Set to True to send WebP to browsers that support it.
  - name: MAX_WIDTH
    group: Images
    default: "0"
    description: >-
      Largest width it will make, in pixels. 0 means no limit.
  - name: MAX_HEIGHT
    group: Images
    default: "0"
    description: >-
      Largest height it will make, in pixels. 0 means no limit.
  - name: RESULT_STORAGE
    group: Storage
    default: ""
    description: >-
      Set to thumbor.result_storages.file_storage to also keep the finished
      pictures.
  - name: RESULT_STORAGE_FILE_STORAGE_ROOT_PATH
    group: Storage
    default: ""
    description: >-
      Where finished pictures are kept when RESULT_STORAGE is on, like
      /data/results.
  - name: HTTP_LOADER_REQUEST_TIMEOUT
    group: Network
    default: "20"
    description: >-
      Seconds to wait when fetching a picture.
---

# Thumbor

Thumbor is an image service. Put the address of a picture in a Thumbor URL with the size you want, and it fetches the picture, crops and resizes it, applies filters and sends back the result. Smart cropping finds faces and other important parts so they stay in the picture.

## Features

- Resize and crop images from the URL, like /unsafe/300x200/smart/<image address>
- Smart cropping with face and feature detection
- Filters: blur, brightness, contrast, round corners, watermarks, format and quality
- WebP and AVIF output
- Signed URLs with your own SECURITY_KEY
- Fetched originals are kept, so the same picture is not downloaded again

## How to use

1. Open Thumbor from your dashboard. The page says WORKING when it is up.
2. In your browser, open http://[ZIMAOS-IP-ADDRESS]:7558/unsafe/300x200/smart/ followed by the address of any picture.
3. Use those URLs in your own websites and apps.

## Before you install

Thumbor has no web interface: it answers image URLs. Open `http://[ZIMAOS-IP-ADDRESS]:7558/healthcheck` to see that it is running, then try `http://[ZIMAOS-IP-ADDRESS]:7558/unsafe/300x200/smart/` followed by the address of a picture. Unsigned (`unsafe`) URLs are on by default, so anyone who can reach the port can use it; to allow only signed URLs set `ALLOW_UNSAFE_URL=False` and your own `SECURITY_KEY` in the app settings. Every other setting is optional and listed in the Variables tab.
