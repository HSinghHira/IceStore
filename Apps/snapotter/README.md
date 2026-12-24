---
site: https://snapotter.com
source: https://github.com/snapotter-hq/SnapOtter
screenshots: [Tools, Image editor, Resize tool]
keywords: [file converter, image editor, PDF tools, video converter, audio, OCR, background removal, batch processing, Stirling PDF, iLovePDF]
services:
  - { name: Web page, path: /, icon: globe }
  - { name: Health, path: /api/v1/health, icon: check }
variables:
  - name: AUTH_ENABLED
    group: Sign-in and accounts
    default: "true"
    description: >-
      true needs a sign-in. false opens every tool to anyone without a sign-in.
      optional keeps it open and shows a sign-in button for the admin.
  - name: ANONYMOUS_ROLE
    group: Sign-in and accounts
    default: "admin"
    description: >-
      Role of visitors who are not signed in when AUTH_ENABLED is false or
      optional. Set to user so they can use tools but not change settings.
  - name: DEFAULT_USERNAME
    group: Sign-in and accounts
    default: "admin"
    description: >-
      User name of the first admin, made on the first start only.
  - name: DEFAULT_PASSWORD
    group: Sign-in and accounts
    default: "admin"
    description: >-
      Password of the first admin, made on the first start only. SnapOtter
      asks for a new one at the first sign-in.
  - name: MAX_USERS
    group: Sign-in and accounts
    default: "0"
    description: >-
      Most user accounts. 0 means no limit.
  - name: SESSION_DURATION_HOURS
    group: Sign-in and accounts
    default: "168"
    description: >-
      Hours until a sign-in runs out.
  - name: OIDC_ENABLED
    group: Sign in with OIDC
    default: "false"
    description: >-
      Set to true to sign in with your own identity provider (Authentik,
      Keycloak, Pocket ID ...). Also set the four values below.
  - name: OIDC_ISSUER_URL
    group: Sign in with OIDC
    default: ""
    description: >-
      Address of the identity provider.
  - name: OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      Client ID from the identity provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      Client secret from the identity provider.
  - name: EXTERNAL_URL
    group: Sign in with OIDC
    default: ""
    description: >-
      The address you open SnapOtter at, like http://192.168.1.20:7651.
      Needed for OIDC sign-in.
  - name: MAX_UPLOAD_SIZE_MB
    group: Limits
    default: "0"
    description: >-
      Largest file people can upload, in MB. 0 means no limit.
  - name: MAX_BATCH_SIZE
    group: Limits
    default: "0"
    description: >-
      Most files in one batch. 0 means no limit.
  - name: FILE_MAX_AGE_HOURS
    group: Limits
    default: "72"
    description: >-
      Hours before uploaded and finished files are deleted.
  - name: RATE_LIMIT_PER_MIN
    group: Limits
    default: "1000"
    description: >-
      Most requests per minute from one address. 0 turns it off.
  - name: DISABLE_AI_TOOLS
    group: Features
    default: "false"
    description: >-
      Set to true to hide every AI tool.
  - name: AI_PRELOAD_BUNDLES
    group: Features
    default: ""
    description: >-
      AI tool bundles to download on start, like background-removal,face-detection,
      or all. Blank downloads nothing until an admin turns a tool on.
  - name: DISABLED_TOOLS
    group: Features
    default: ""
    description: >-
      Comma-separated list of tool ids to hide.
  - name: DEFAULT_THEME
    group: Features
    default: "light"
    description: >-
      light or dark.
  - name: DEFAULT_LOCALE
    group: Features
    default: "en"
    description: >-
      Language of the web page for new users, like en, de or fr.
  - name: ANALYTICS_ENABLED
    group: Features
    default: ""
    description: >-
      Set to false to turn off SnapOtter's basic usage analytics. It can
      also be turned off in the admin settings.
  - name: WEBDAV_SOURCE_URL
    group: Nextcloud / WebDAV
    default: ""
    description: >-
      WebDAV address people can pick files from (Nextcloud, ownCloud ...).
  - name: WEBDAV_SOURCE_USERNAME
    group: Nextcloud / WebDAV
    default: ""
    description: >-
      User name for the WebDAV folder.
  - name: WEBDAV_SOURCE_PASSWORD
    group: Nextcloud / WebDAV
    default: ""
    description: >-
      Password for the WebDAV folder.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
---

# SnapOtter

SnapOtter is a file toolkit that runs on your own server, so your files never leave it. It has more than 200 tools: resize, crop and convert pictures, turn a screen recording into a GIF, merge PDFs, transcribe a voice memo, convert a spreadsheet to CSV and much more. Tools can be chained into pipelines, run on many files at once, or called from the REST API. PostgreSQL and Redis run inside the same container.

## Features

- 200+ tools for images, video, audio, PDFs and data files
- Image editor with layers
- Local AI tools (background removal, upscaling, OCR, transcription), downloaded when you turn them on
- Batch processing and pipelines
- REST API, users and roles, OIDC sign-in
- Files stay on your server

## How to use

1. Open SnapOtter and sign in with admin / admin.
2. Pick a new password when it asks.
3. Pick a tool, drop your files in and download the result.

## Before you install

SnapOtter starts with the user name **admin** and the password **admin** and asks for a new password at the first sign-in. The first start takes about 3 minutes while the built-in PostgreSQL is set up. Open it at `http://[ZIMAOS-IP-ADDRESS]:7651`. Upload limits, sign-in rules, OIDC and the AI tools are in the Variables tab; add them in the app settings. The image is large (several GB on amd64, which includes the CUDA libraries for AI tools); it runs on the CPU without a graphics card.
