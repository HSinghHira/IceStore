---
source: https://github.com/SinTan1729/chhoto-url
keywords: [url shortener, short links, links, qr codes, Bitly]
screenshots: [Links list, On a phone]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CHHOTO_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The admin password. Empty uses the one made on the first start,
      shown in the CREDENTIALS box in the app log and kept in
      /data/.icestore-secrets.
  - name: CHHOTO_PASSWORD_HASH_ALGORITHM
    group: Sign-in
    default: ""
    description: >-
      Argon2 or SHA512 when CHHOTO_PASSWORD holds a hash instead of the
      password itself.
  - name: CHHOTO_API_KEY
    group: Sign-in
    default: ""
    description: >-
      Key for the API and command-line tools. Empty uses the one made on
      the first start, in /data/.icestore-secrets.
  - name: CHHOTO_OIDC_ISSUER_URL
    group: Sign-in
    default: ""
    description: >-
      Your OpenID Connect provider (Pocket ID, Authelia, Authentik),
      to log in with it. Needs CHHOTO_OIDC_CLIENT_ID and
      CHHOTO_SITE_URL too.
  - name: CHHOTO_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Client ID from your OpenID Connect provider.
  - name: CHHOTO_OIDC_CUSTOM_CLAIM
    group: Sign-in
    default: ""
    description: >-
      A claim people must have to log in, like groups=shortener.
  - name: CHHOTO_SITE_URL
    group: Links
    default: ""
    description: >-
      Your public address, like https://s.example.com. Copied links and
      QR codes use it. Empty uses the address you opened the app with.
  - name: CHHOTO_SLUG_LENGTH
    group: Links
    default: "8"
    description: >-
      Length of made-up names when CHHOTO_SLUG_STYLE is UID (4 to 32).
      Use 16 or more for many thousands of links.
  - name: CHHOTO_ALLOW_CAPITAL_LETTERS
    group: Links
    default: "False"
    description: >-
      True allows capital letters in short names.
  - name: CHHOTO_EXTRA_PROTOCOLS
    group: Links
    default: ""
    description: >-
      More link types to allow besides http, https, ftp and magnet,
      separated by commas, like obsidian,ftps.
  - name: CHHOTO_PUBLIC_MODE
    group: Public mode
    default: ""
    description: >-
      Enable lets anyone add links without logging in. Listing and
      deleting links still needs the password.
  - name: CHHOTO_PUBLIC_MODE_EXPIRY_DELAY
    group: Public mode
    default: ""
    description: >-
      In public mode, links from visitors expire after this many
      seconds.
  - name: CHHOTO_DISABLE_FRONTEND
    group: Look
    default: "False"
    description: >-
      True turns the web page off; only short links and the API work.
  - name: CHHOTO_CUSTOM_SITE_TITLE
    group: Look
    default: ""
    description: >-
      Your own site title, plain text.
  - name: CHHOTO_CUSTOM_SITE_NOTICE
    group: Look
    default: ""
    description: >-
      A line shown under the title. HTML is allowed.
  - name: CHHOTO_FRONTEND_PAGE_SIZE
    group: Look
    default: "10"
    description: >-
      How many links each page of the list shows.
  - name: CHHOTO_DISABLE_BACKUPS
    group: Database
    default: "False"
    description: >-
      True stops the automatic database backups. Only do this when you
      back up the data folder another way.
  - name: CHHOTO_SQLITE_ENSURE_ACID
    group: Database
    default: "True"
    description: >-
      False trades a little safety on power loss for speed under heavy
      load.
  - name: CHHOTO_CACHE_CONTROL_HEADER
    group: Network
    default: ""
    description: >-
      Cache-Control headers to send, like no-cache, private.
  - name: RUST_LOG
    group: Logs
    default: "warn,chhoto_url=info,actix_session::middleware=error"
    description: >-
      How much is logged. warn,chhoto_url=debug,actix_session::middleware=error
      logs a bit more.
---

# Chhoto URL

Chhoto URL is a small and fast URL shortener. Paste a long link, pick a name or let it make one, and share the short link. It counts hits without tracking anybody, and keeps everything in one SQLite file.

## Features

- Pick your own short name, or get a made-up one like `gifted-ramanujan`
- Links that expire after a time you choose
- Edit, pause and add notes to links; search them all
- QR code for every link
- Hit counts without tracking, cookies or logs of visitors
- API with a key, sign-in with OpenID Connect, and a public mode where anyone can add links
- Automatic database backups, mobile-friendly page with dark mode

## How to use

1. Open the app log in ZimaOS and find the password in the CREDENTIALS box.
2. Open Chhoto URL from the ZimaOS dashboard and log in.
3. Paste a long link, pick a name if you like, and press **Shorten**.

## Before you install

- **Your password is made for you** on the first start and shown in the CREDENTIALS box in the app log. Set `CHHOTO_PASSWORD` in the app settings to choose your own.
- **Short links work on your home network** at http://[ZIMAOS-IP-ADDRESS]:7120/name. For links that work everywhere, put a reverse proxy or tunnel in front of port 7120 and set `CHHOTO_SITE_URL` to that address.
- The password is sent in plain text over http; use HTTPS through a reverse proxy when you log in from outside your home.
- The IceStore image is upstream's Alpine image plus a start script that makes the password, API key and session key once (upstream's example ships one fixed password). They are in `data/.icestore-secrets`.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.
