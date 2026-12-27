---
site: https://github.com/kgretzky/pwndrop
source: https://github.com/linuxserver/docker-pwndrop
keywords: [pwndrop, file sharing, upload, share link, file server, transfer]
---

# pwndrop

pwndrop is a small, self-hosted file sharing server. You upload files on a private admin page and each one gets a public link. Links can be turned on and off, and a file can show a harmless decoy until you switch it.

## Features

- Upload files and share a link
- Turn each link on or off
- Decoy files and redirects
- Private admin page at a secret path
- Single small binary

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8240/pwndrop right after installing.
2. Make your admin account there.
3. Upload a file and copy its link.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8240/pwndrop right after installing, because the first person to open it makes the admin account. Change SECRET_PATH in the app settings if you want the admin page at another address.
