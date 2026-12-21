---
source: https://github.com/HSinghHira/IceTools
keywords: [pdf tools, file tools, developer tools, converter, utilities]
screenshots: [Dashboard (dark), Dashboard (light), Sign in]
services:
  - { name: Dashboard, path: /, icon: grid }
  - { name: IT-Tools, path: /it-tools/, icon: code }
  - { name: xtools, path: /x-tools/, icon: code }
  - { name: CyberChef, path: /cyberchef/, icon: code }
  - { name: BentoPDF, path: /bentopdf/, icon: file-code }
  - { name: ConvertX, path: /convertx/, icon: package }
  - { name: Stirling-PDF, path: /stirling-pdf/, icon: file-code }
  - { name: OmniTools, path: /, icon: globe, port: 7036 }
  - { name: VERT, path: /, icon: globe, port: 7037 }
variables:
  - name: ICETOOLS_HTTPS
    group: HTTPS
    default: "true"
    description: >-
      Set to false to serve plain http on all three ports instead, for use
      behind your own reverse proxy with a real domain.
  - name: SESSION_DAYS
    group: Sign-in
    default: "30"
    description: >-
      How many days a sign-in lasts.
  - name: ICETOOLS_RESET_ADMIN
    group: Sign-in
    default: ""
    description: >-
      Set to true and restart to delete the account and get the "create
      your account" page back (forgotten password). Remove it afterwards.
      Tool data is kept.
  - name: OMNITOOLS_URL
    group: Reverse proxy
    default: ""
    description: >-
      The full address of OmniTools behind a reverse proxy, like
      https://omnitools.example.com. Left out, the dashboard links to port
      7036.
  - name: VERT_URL
    group: Reverse proxy
    default: ""
    description: >-
      The full address of VERT behind a reverse proxy, like
      https://vert.example.com. Left out, the dashboard links to port 7037.
  - name: VERTD_FORCE_GPU
    group: VERT video
    default: ""
    description: >-
      Which hardware converts video: intel, amd, nvidia or cpu. Left out,
      vertd finds the GPU itself and falls back to the CPU. Add the device
      /dev/dri in the app settings for an Intel or AMD GPU.
  - name: VERTD_VAAPI_DEVICE_PATH
    group: VERT video
    default: "/dev/dri/renderD128"
    description: >-
      The Intel or AMD GPU device to use, if yours is not renderD128.
  - name: MAX_UPLOAD_BYTES
    group: VERT video
    default: ""
    description: >-
      Largest video VERT can send to vertd, in bytes (2147483648 is 2 GB).
      Left out, there is no limit.
  - name: AUTO_DELETE_EVERY_N_HOURS
    group: ConvertX
    default: "24"
    description: >-
      Converted files are deleted after this many hours. 0 keeps them.
  - name: MAX_CONVERT_PROCESS
    group: ConvertX
    default: "0"
    description: >-
      How many conversions run at once. 0 means no limit.
  - name: HIDE_HISTORY
    group: ConvertX
    default: "false"
    description: >-
      Set to true to hide ConvertX's history page.
  - name: LANGUAGE
    group: ConvertX
    default: "en"
    description: >-
      ConvertX's language for dates, like en or de.
  - name: FFMPEG_ARGS
    group: ConvertX
    default: ""
    description: >-
      Extra FFmpeg input options for ConvertX, like -hwaccel vaapi.
  - name: FFMPEG_OUTPUT_ARGS
    group: ConvertX
    default: ""
    description: >-
      Extra FFmpeg output options for ConvertX, like -preset veryfast.
  - name: LANGS
    group: Stirling-PDF
    default: ""
    description: >-
      Extra OCR languages to install, like deu,fra. English is built in.
  - name: SYSTEM_DEFAULTLOCALE
    group: Stirling-PDF
    default: "en-US"
    description: >-
      Stirling-PDF's interface language, like de-DE.
  - name: SYSTEM_MAXFILESIZE
    group: Stirling-PDF
    default: ""
    description: >-
      Largest file Stirling-PDF accepts, in MB.
  - name: UI_APPNAME
    group: Stirling-PDF
    default: ""
    description: >-
      A different name for Stirling-PDF in its own page title.
  - name: JAVA_CUSTOM_OPTS
    group: Stirling-PDF
    default: ""
    description: >-
      Extra Java options for Stirling-PDF, like -Xmx1g to cap its memory.
---

# IceTools

IceTools puts eight popular self-hosted tools in one app with one login and one dashboard: IT-Tools, xtools, CyberChef, OmniTools, VERT (with its video server vertd), ConvertX, BentoPDF and Stirling-PDF.

## Features

- One account for every tool, made on the first visit (no sign-up page after that)
- A dashboard with all eight tools
- Convert files, edit PDFs, encode data and use developer helpers
- Video conversion on your own server with vertd
- HTTPS on your home network without a domain, so every browser feature works (camera, clipboard, offline apps)
- Turn off the tools you don't need to save memory

## How to use

1. Open IceTools and create your account.
2. Pick a tool on the dashboard.
3. Next time, sign in with the same user name and password.

## Before you install

**Set `ICETOOLS_ADDRESS` first.** It starts as `[ZIMAOS-IP-ADDRESS]`: replace it with your ZimaOS IP, like `192.168.1.20`. IceTools serves HTTPS with its own certificate made for that address. Your browser warns the first time; choose Advanced and go on, then use the **Trust this device** link (https://[ZIMAOS-IP-ADDRESS]:7035/trust) once per device to stop the warning for good.

Open https://[ZIMAOS-IP-ADDRESS]:7035 right after the first start: the first visit makes the account, and after that IceTools only shows a sign-in page. Most tools live under that address (/it-tools/, /x-tools/, /cyberchef/, /bentopdf/, /convertx/, /stirling-pdf/); OmniTools is on port 7036 and VERT on port 7037, covered by the same sign-in. The image is large (6 to 8 GB) and uses about 1 to 1.5 GB of memory with everything on; put `stirling-pdf,convertx` in `DISABLED_TOOLS` to save about 1 GB. Stirling-PDF needs 1 to 3 minutes after the first start. For video on an Intel or AMD GPU, add the device `/dev/dri` in the app settings. IceTools runs privileged because its server tools run in their own filesystems. Built from [HSinghHira/IceTools](https://github.com/HSinghHira/IceTools); more settings are in the Variables tab.
