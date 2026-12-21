---
source: https://github.com/karimz1/imgcompress
keywords: [image compression, image converter, image editor, upscaling, ai, TinyPNG]
screenshots: [Upload and settings, Image editor]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: MAX_UPLOAD_SIZE_MB
    group: Limits
    default: "40960"
    description: >-
      The largest upload per file in MB.
  - name: WEB_WORKERS
    group: Limits
    default: "auto"
    description: >-
      How many web workers run; auto is one per CPU core. Lower it
      on small machines to save memory.
  - name: DISABLE_STORAGE_MANAGEMENT
    group: Privacy
    default: "false"
    description: >-
      true hides the storage page that lists converted files.
  - name: DISABLE_LOGO
    group: Look
    default: "false"
    description: >-
      true hides the mascot for a plainer page.
  - name: NOTIFY_URL
    group: Notifications
    default: ""
    description: >-
      An Apprise address (like ntfy://ntfy.example.com/topic) that
      gets a message when a job finishes.
  - name: PUBLIC_BASE_URL
    group: Notifications
    default: ""
    description: >-
      The address you open ImgCompress at, like
      http://[ZIMAOS-IP-ADDRESS]:7130, so the message links to the
      result.
---

# ImgCompress

ImgCompress makes images smaller and converts between 70+ formats (HEIC, PSD, SVG, PDF, AVIF, WebP and more) in a simple web page. It also edits images, makes small ones bigger with AI and removes backgrounds. Everything runs inside the container; your files never leave your server.

## Features

- Compress many images at once, by quality or by target file size
- Convert 70+ formats, including HEIC, PSD, SVG and PDF
- Editor for cropping, exact sizes, text, logos and backgrounds
- AI upscaling up to 16K and background removal, offline
- Images to a paginated PDF
- 12 languages, works offline after the first start

## How to use

1. Open ImgCompress from the ZimaOS dashboard.
2. Drop in your images and pick the output format and quality.
3. Press Start Converting and download the results.

## Before you install

- **There is no login.** Anyone who can open the page can use it and see converted files under storage; set `DISABLE_STORAGE_MANAGEMENT` to `true` to hide that.
- AI upscaling is heavy on the CPU; a big image takes minutes.
- Results are temporary, so download them when they are done.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

ImgCompress is at http://[ZIMAOS-IP-ADDRESS]:7130.
