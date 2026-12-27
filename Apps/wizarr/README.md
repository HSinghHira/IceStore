---
site: https://wizarr.dev/
source: https://github.com/wizarrrr/wizarr
screenshots: [Dashboard, People, Servers, New invitation]
keywords: [wizarr, invitations, jellyfin, plex, emby, onboarding, users]
variables:
  - name: DISABLE_BUILTIN_AUTH
    group: Security
    default: "false"
    description: >-
      Set to true only when a sign-in proxy in front of Wizarr
      checks logins.
---

# Wizarr

Wizarr makes it easy to invite people to your media server. Send a link, and Wizarr makes their Plex, Jellyfin, Emby or Audiobookshelf account and walks them through installing the apps.

## Features

- Invitation links with limits and expiry
- Plex Jellyfin Emby and Audiobookshelf
- Step-by-step guide for new users
- Library access per invitation
- Request app and Discord links

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7969 and make your admin account.
2. Connect your media server under Settings.
3. Make an invitation and send the link.

## Before you install

Open the page right after installing and make the admin account; until then anyone on your network can. Type media server addresses with your ZimaOS IP, not localhost.
