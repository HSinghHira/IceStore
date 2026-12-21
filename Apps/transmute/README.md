---
screenshots: [Workspace, Uploaded files, Previously converted, Settings]
site: https://transmute.sh
keywords: [file converter, video converter, image converter, document converter, compress, ffmpeg, pdf, CloudConvert, Convertio]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: API Docs, path: /api/docs, icon: code }
variables:
  - name: APP_URL
    group: Server
    default: ""
    description: >-
      The address you open Transmute at, like
      http://[ZIMAOS-IP-ADDRESS]:7329 or https://convert.example.com. Only
      needed for OIDC sign-in or a reverse proxy on a sub-path.
  - name: AUTH_SECRET_KEY
    group: Server
    default: ""
    description: >-
      The key that signs sign-in tokens. Leave it out: each install makes its
      own on first start and keeps it in the data folder as .auth_secret_key.
      Changing it signs everyone out once.
  - name: AUTH_ACCESS_TOKEN_EXPIRE_MINUTES
    group: Server
    default: "60"
    description: >-
      How many minutes a sign-in lasts before people sign in again.
  - name: ALLOW_UNAUTHENTICATED
    group: Server
    default: "false"
    description: >-
      Set to true to let guests use Transmute without an account.
  - name: MAX_CHUNK_SIZE
    group: Server
    default: "0"
    description: >-
      The largest single upload or download request in bytes; bigger files
      are sent in pieces. Set it when a reverse proxy limits request size,
      like 50000000. 0 means no limit.
  - name: ALLOWED_PRIVATE_DOWNLOAD_CIDRS
    group: Server
    default: ""
    description: >-
      Private addresses Transmute may download files from by URL, as a
      comma-separated list like 192.168.1.20/32. Anyone who can use
      Transmute, guests too, can then reach every port on those hosts. Empty
      means public addresses only.
  - name: CONVERSION_WORKER_CONCURRENCY
    group: Performance
    default: "5"
    description: >-
      How many conversions run at the same time.
  - name: COMPRESSION_WORKER_CONCURRENCY
    group: Performance
    default: "5"
    description: >-
      How many compressions run at the same time.
  - name: CONVERSION_JOB_STALE_AFTER_MINUTES
    group: Performance
    default: "60"
    description: >-
      A job still running after a restart and older than this many minutes
      is marked failed.
  - name: OCRMYPDF_JOBS
    group: PDF
    default: "1"
    description: >-
      How many PDF pages are read with OCR at the same time.
  - name: PDF2DOCX_BATCH_SIZE
    group: PDF
    default: "10"
    description: >-
      How many PDF pages are read at a time when making Word files.
  - name: INVALIDATE_PDF_DIGITAL_SIGNATURES
    group: PDF
    default: "false"
    description: >-
      Set to true to let PDF to PDF/A conversions remove digital signatures
      from signed PDFs. Otherwise signed PDFs are refused.
  - name: TRANSMUTE_FFMPEG_ACCEL
    group: GPU
    default: none
    description: >-
      Video encoding on a GPU: none, nvidia, qsv (Intel Tiger Lake and newer)
      or vaapi (older Intel and AMD). The GPU must also be passed to the
      container in the app settings (/dev/dri for Intel and AMD).
  - name: TRANSMUTE_FFMPEG_VAAPI_DEVICE
    group: GPU
    default: /dev/dri/renderD128
    description: >-
      The render node for vaapi, if your GPU uses another one.
  - name: TRANSMUTE_MESH_ACCEL
    group: GPU
    default: none
    description: >-
      Set to nvidia to draw 3D previews on an NVIDIA GPU.
  - name: OIDC_ISSUER_URL
    group: OIDC / SSO
    default: ""
    description: >-
      Your sign-in provider's address, like
      https://auth.example.com/application/o/transmute/. Turns on SSO sign-in.
      Also set APP_URL.
  - name: OIDC_INTERNAL_URL
    group: OIDC / SSO
    default: ""
    description: >-
      Another address Transmute uses to reach the provider from inside
      Docker. Leave it out to use OIDC_ISSUER_URL.
  - name: OIDC_CLIENT_ID
    group: OIDC / SSO
    default: ""
    description: >-
      The client ID from your sign-in provider.
  - name: OIDC_CLIENT_SECRET
    group: OIDC / SSO
    default: ""
    description: >-
      The client secret from your sign-in provider.
  - name: OIDC_DISPLAY_NAME
    group: OIDC / SSO
    default: SSO
    description: >-
      The name on the sign-in button.
  - name: OIDC_USERNAME_CLAIM
    group: OIDC / SSO
    default: preferred_username
    description: >-
      The claim Transmute takes the user name from.
  - name: OIDC_AUTO_CREATE_USERS
    group: OIDC / SSO
    default: "true"
    description: >-
      Set to false so only people who already have an account can sign in
      with SSO.
  - name: OIDC_AUTO_LAUNCH
    group: OIDC / SSO
    default: "false"
    description: >-
      Set to true to go straight to the SSO sign-in instead of the sign-in
      page.
---

# Transmute

Transmute is a private file converter and compressor. It turns images, video, audio, documents, spreadsheets, subtitles and fonts into other formats, or makes them smaller, right on your server. Nothing is sent to an outside service, and there are no file size limits or watermarks.

## Features

- 100+ formats: images, video, audio, documents, spreadsheets, subtitles, fonts and 3D models
- Compress supported files to make them smaller
- User accounts with roles, API keys and optional OIDC / SSO sign-in
- A REST API with OpenAPI docs at `/api/docs` for automation
- Eight built-in themes, with automatic light and dark mode
- Optional GPU video encoding (NVIDIA, Intel QSV or VA-API)

## How to use

1. Open Transmute at `http://[ZIMAOS-IP-ADDRESS]:7329`.
2. Make your admin account on the first page.
3. Drop files into the workspace, pick the format you want and start the conversion.
4. Download the results, or find earlier ones under Previously Converted.
5. Add more users, API keys and themes in Settings.

## Before you install

Nothing needs to be set. The first start takes about a minute; then open `http://[ZIMAOS-IP-ADDRESS]:7329` and make your admin account (the first account is the admin). Each install makes its own sign-in key on first start and keeps it in the data folder as `.auth_secret_key`, so people stay signed in after restarts. Conversions of big videos and documents use a lot of memory; the app may use up to 4 GB. More settings, like OIDC sign-in, guest access and GPU video encoding, are in the Variables tab; add them in the app settings. Upstream advises keeping Transmute on your home network, or behind a reverse proxy with https if you open it to the internet.
