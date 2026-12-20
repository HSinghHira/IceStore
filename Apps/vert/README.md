---
site: https://vert.sh/
source: https://github.com/VERT-sh/VERT
keywords: [file converter, video converter, image converter, conversion, CloudConvert]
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
  - name: CERT_HOSTS
    group: HTTPS
    default: ""
    description: >-
      Comma-separated IP addresses and names to put in the self-signed
      https certificate, like 192.168.1.20,zima.local. Only needed if you
      want to trust the certificate on your devices (import cert.pem from
      the certs folder) so the browser stops warning. The certificate is
      made again when this changes, unless you put your own there.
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
- Built-in https (self-signed or your own certificate), which VERT needs to convert in the browser
- No ads, nothing stored, nothing to back up

## How to use

1. Open VERT from your dashboard. It opens on https (port 7111); the first time, accept the browser's certificate warning (Advanced, then Proceed).
2. Drop a file onto the upload box, or click it to pick one.
3. Choose the format you want.
4. Click convert, then download the result.

## Before you install

Nothing needs to be set first. VERT's web app and vertd run in one container. Use https://[ZIMAOS-IP-ADDRESS]:7111: VERT's in-browser converters (wasm-vips, the vectorizer, multi-threaded FFmpeg) need cross-origin isolation, which browsers only allow on https, so on plain http they fail. The app makes its own self-signed certificate on first start, so the browser warns once; click Advanced, then Proceed. To get rid of the warning, put your own `cert.pem` (full chain) and `key.pem` in the `certs` folder of the app and restart, or set CERT_HOSTS to your IP and import `cert.pem` on your devices. vertd is at the same address plus /vertd, and VERT uses that by itself, whatever IP, domain or proxy you open it through. Video converts on the CPU unless you add the device `/dev/dri` (Intel or AMD GPU) in the app settings; NVIDIA needs the NVIDIA container runtime and is not set up here. If you used VERT before and videos still go to vert.sh, open VERT's Settings, pick Custom under vertd and type https://[ZIMAOS-IP-ADDRESS]:7111/vertd. Port 6118 is still there on plain http, for a reverse proxy with your domain that adds its own https. More settings (GPU choice, upload size limit) are in the Variables tab and are added in the app settings.
