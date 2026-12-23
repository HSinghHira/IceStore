---
site: https://pastefy.app
source: https://github.com/interaapps/pastefy
screenshots: [Home, Paste view]
keywords: [pastebin, code, snippets, share, gist, paste, Pastebin, GitHub Gist]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: OAUTH2_GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Turns on GitHub sign-in. Set OAUTH2_GITHUB_CLIENT_SECRET too.
      Google, Discord, Twitch and InteraApps work the same way.
  - name: OAUTH2_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Turns on sign-in with your own OIDC provider. Set
      OAUTH2_OIDC_CLIENT_SECRET, OAUTH2_OIDC_AUTH_ENDPOINT,
      OAUTH2_OIDC_TOKEN_ENDPOINT and OAUTH2_OIDC_USERINFO_ENDPOINT too.
  - name: PASTEFY_LOGIN_REQUIRED
    group: Access
    default: "false"
    description: >-
      true makes people sign in for everything.
  - name: PASTEFY_LOGIN_REQUIRED_CREATE
    group: Access
    default: "false"
    description: >-
      true makes people sign in to create pastes.
  - name: PASTEFY_LOGIN_REQUIRED_READ
    group: Access
    default: "false"
    description: >-
      true makes people sign in to read pastes.
  - name: PASTEFY_GRANT_ACCESS_REQUIRED
    group: Access
    default: "false"
    description: >-
      true makes new accounts wait for an admin to approve them.
  - name: PASTEFY_PUBLIC_PASTES
    group: Access
    default: "false"
    description: >-
      true shows a public pastes section.
  - name: PASTEFY_LIST_PASTES
    group: Access
    default: "false"
    description: >-
      true turns on the page that lists all pastes.
  - name: PASTEFY_PUBLIC_STATS
    group: Access
    default: "false"
    description: >-
      true makes the stats page public.
---

# Pastefy

Pastefy is a pastebin for code snippets. Paste code with syntax highlighting, put pastes in folders, encrypt them in your browser, fork them and share a link or the raw text.

## Features

- Syntax highlighting for many languages
- Folders to organize your pastes
- Client-side encryption for secret pastes
- Multi-file pastes, forks and raw links
- Public, unlisted and private pastes
- REST API, CLI and editor plugins
- Optional sign-in with GitHub, Google, Discord, Twitch or OIDC
- MariaDB inside; no other containers

## How to use

1. Set SERVER_NAME to your ZimaOS IP address and port 7432 so share links work.
2. Open Pastefy, paste some code and press submit.
3. Copy the link to share it.

## Before you install

Set SERVER_NAME to http://[ZIMAOS-IP-ADDRESS]:7432 with your ZimaOS IP address, so share and raw links point at your server. Pastefy works without accounts; sign-in needs an OAuth provider such as GitHub.
