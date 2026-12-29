---
site: https://pyload.net
source: https://github.com/pyload/pyload
screenshots: [Downloads]
keywords: [download manager, downloader, file hosts, JDownloader]
---

# pyLoad

pyLoad is a download manager that runs on your server. Paste links or container files and it downloads them in the background, with support for many file hosting sites, premium accounts and captchas.

## Features

- Downloads from direct links and hundreds of file hosts
- Premium accounts and debrid services
- Queue, packages, speed limits and scheduling
- Unpacks archives when they finish
- Click'n'Load and container files (DLC, CCF, RSDF)
- Plugins and a REST API

## How to use

1. Sign in with `pyload` / `pyload` and change the password at once.
2. Click Add, paste your links and start the package.
3. Find finished files in `/DATA/Downloads/pyload`.

## Before you install

pyLoad starts with its well-known login, `pyload` / `pyload`. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7304` right after installing and change the password under Settings > Users. Finished downloads are saved to `/DATA/Downloads/pyload`; change that volume before you install to save them elsewhere. Every other setting (speed limits, premium accounts, plugins, unpacking) is on the Settings page and saved in `/DATA/AppData/pyload/config`. Upstream's newest release is still the 0.5.0 beta, which this linuxserver.io image ships. The app is ready about 20 seconds after it starts.
