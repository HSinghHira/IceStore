---
site: https://vert.sh/
source: https://github.com/VERT-sh/VERT
services:
  - { name: Web App, path: /, icon: globe }
  - { name: vertd (video server), path: /vertd/api/version, icon: server }
variables:
  - name: VERTD_FORCE_GPU
    group: Video (vertd)
    default: ""
    description: >-
      Which hardware converts video: intel, amd, nvidia or cpu. Left out,
      vertd finds the GPU itself and falls back to the CPU.
  - name: VERTD_VAAPI_DEVICE_PATH
    group: Video (vertd)
    default: "/dev/dri/renderD128"
    description: >-
      The Intel or AMD GPU device to use, if yours is not renderD128.
  - name: MAX_UPLOAD_BYTES
    group: Video (vertd)
    default: ""
    description: >-
      Largest video people can send, in bytes (2147483648 is 2 GB). Left
      out, there is no limit. Worth setting if VERT is open to the
      internet.
  - name: CORS_ORIGINS
    group: Video (vertd)
    default: "*"
    description: >-
      Comma-separated web addresses allowed to use this vertd from another
      site, like https://vert.example.com. VERT itself uses the same
      address, so it always works.
---

# VERT

VERT is an open-source file converter. Images, audio and documents convert right in your browser with WebAssembly. Video converts on your own server with vertd, VERT's video server, which is built into this app. Nothing goes to a cloud service.

## Features

- Images, audio and documents convert in your browser (ImageMagick, FFmpeg and Pandoc under the hood)
- Video converts on your own server with the built-in vertd (FFmpeg)
- 250+ file formats across images, audio, documents and video
- Uses an Intel or AMD GPU for video when you pass one in, the CPU otherwise
- No ads, nothing stored, nothing to back up

## How to use

1. Open VERT from your dashboard.
2. Drop a file onto the upload box, or click it to pick one.
3. Choose the format you want.
4. Click convert, then download the result.

## Before you install

Nothing needs to be set first. VERT's web app and vertd run in one container: the page is at http://[ZIMAOS-IP-ADDRESS]:6118 and vertd at http://[ZIMAOS-IP-ADDRESS]:6118/vertd, and VERT uses that address by itself, whatever IP, domain or https proxy you open it through. Video converts on the CPU unless you add the device `/dev/dri` (Intel or AMD GPU) in the app settings; NVIDIA needs the NVIDIA container runtime and is not set up here. If you used VERT before and videos still go to vert.sh, open VERT's Settings, pick Custom under vertd and type http://[ZIMAOS-IP-ADDRESS]:6118/vertd. Plain http works; to reach VERT from the internet, put a reverse proxy with your domain in front of port 6118. More settings (GPU choice, upload size limit) are in the Variables tab and are added in the app settings.
