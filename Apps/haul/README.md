---
source: https://github.com/firsttris/haul
screenshots: [Downloads, Done, Accounts and plugins]
keywords: [download manager, file hosters, JDownloader, pyLoad, yt-dlp, unrar, debrid, downloads]
variables:
  - name: HAUL_USER
    group: Sign-in
    default: ""
    description: >-
      Makes this login on the first start instead of the setup
      page. Set it with HAUL_PASSWORD.
  - name: HAUL_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The password for HAUL_USER.
  - name: APP_SECRET
    group: Security
    default: ""
    description: >-
      Your own key for saved hoster accounts. Leave it empty and
      Haul makes one in config/secret.
  - name: HAUL_CF_SOLVER
    group: Hosters
    default: ""
    description: >-
      Address of Byparr or FlareSolverr, like
      http://192.168.1.10:8191, for hosters behind Cloudflare.
  - name: HAUL_CAPTCHA_SOLVER
    group: Hosters
    default: ""
    description: >-
      A captcha service: 2captcha, capsolver, anticaptcha,
      ohmycaptcha or custom.
  - name: HAUL_CAPTCHA_SOLVER_KEY
    group: Hosters
    default: ""
    description: >-
      The API key for the captcha service.
  - name: RUST_LOG
    group: Logs
    default: "info,sqlx=warn"
    description: >-
      Log level. info,haul=debug also saves the pages of failed
      downloads.
---

# Haul

Haul queues, downloads and unpacks files from file hosters, cloud storage links and video sites, and shows live progress in its web page. Add your premium hoster accounts, paste links or send them with the browser extension, and Haul fetches them, joins split archives and extracts them into one folder per package. It is a small Rust program that uses little memory.

## Features

- Queue and download links from file hosters and cloud storage
- Video sites through the built-in yt-dlp
- Unpacks split RAR and 7z archives by itself
- Premium hoster accounts, stored encrypted
- Browser extension and Click'n'Load from the web page
- Plugins for more hosters

## How to use

1. Open the app log and find the setup code.
2. Open http://[ZIMAOS-IP-ADDRESS]:8698, enter the setup code and make your login.
3. Add your hoster accounts under Accounts and plugins, then paste links to download.

## Before you install

Haul prints a setup code in the app log on the first start. You need it to make your login. Finished downloads are in /DATA/Downloads/Haul. More settings are in the Variables tab; add them in the app settings.
