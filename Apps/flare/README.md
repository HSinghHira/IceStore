---
source: https://github.com/FlintSH/Flare
screenshots: [Uploaded files with their links ready to copy, A shared image page, A paste with syntax highlighting, The upload page]
keywords: [file host, file sharing, ShareX, screenshots, pastebin, url shortener, Zipline, uploads]
variables:
  - name: NEXTAUTH_SECRET
    group: Server
    default: ""
    description: >-
      Your own session secret. Leave it out to use the one made on first
      start. Changing it signs everyone out.
---

# Flare

Flare is your own place to upload files, screenshots and code and share them with a link. Drop files in the browser or send them straight from ShareX, Flameshot or your phone, make pastes and short links, and choose for each upload who can see it and when it expires.

## Features

- Upload files and folders by drag and drop, paste or ShareX, Flameshot and other screenshot tools
- Public, private or password-protected uploads that can expire on their own
- Share pages with image previews, video and audio players and rich embeds in chat apps
- Pastes with syntax highlighting and short links
- Folders, tags, search inside images (OCR) and a timeline of your files
- Several users with roles, invites, quotas, two-factor sign-in and passkeys

## How to use

1. Set NEXTAUTH_URL to http://[ZIMAOS-IP-ADDRESS]:7593 and install.
2. Open Flare at that address and go to /setup.
3. Make your account. The first account is the admin.
4. Upload a file, then set up your screenshot tool in Profile.

## Before you install

Set `NEXTAUTH_URL` to `http://[ZIMAOS-IP-ADDRESS]:7593` (the address you will open Flare at, with the port) before you install: signing in and saving only work from that address. Then open `http://[ZIMAOS-IP-ADDRESS]:7593/setup` and make your account; the first account is the admin. The first start takes about a minute.
