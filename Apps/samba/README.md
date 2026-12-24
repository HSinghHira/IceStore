---
source: https://github.com/dockur/samba
keywords: [smb, cifs, file sharing, network share, nas, windows share, file server]
services:
  - { name: SMB share, path: /, icon: server }
variables:
  - name: RW
    group: Share
    default: "true"
    description: >-
      Set to false to make the share read-only.
  - name: UID
    group: Share
    default: "auto"
    description: >-
      User id that owns new files. auto uses the owner of the shared
      folder (1000 when that is root).
  - name: GID
    group: Share
    default: "auto"
    description: >-
      Group id that owns new files. auto works like UID.
---

# Samba

Samba shares one folder over SMB, the file sharing that Windows, macOS and Linux all speak. Use it to share a folder with its own user and password, apart from ZimaOS's own sharing. It listens on port 7455, because ZimaOS already uses 445.

## Features

- One SMB share with its own name, user and password
- Read-write or read-only
- Several users with a users.conf file
- Works with Windows, macOS and Linux
- Small Alpine image

## How to use

1. Find the password in the app log, in the box marked CREDENTIALS.
2. On a Mac, press Command-K in Finder and type `smb://[ZIMAOS-IP-ADDRESS]:7455/Shared`
3. On Linux, open `smb://[ZIMAOS-IP-ADDRESS]:7455/Shared` in the file manager.
4. On Windows 11, run `net use S: \\[ZIMAOS-IP-ADDRESS]\Shared /TCPPORT:7455` in a terminal.

## Before you install

Pick the folder to share by changing the host folder of `/shared` in the app settings; it starts as an empty folder in AppData. The password is made on the first start and shown in the app log, in the box marked CREDENTIALS; set `PASS` to pick your own. The share is on port 7455, not 445 (ZimaOS uses 445 for its own sharing), so Windows needs `net use ... /TCPPORT:7455` (Windows 11 24H2 or newer); macOS and Linux take the port in the `smb://` address. For several users, mount a `users.conf` at `/etc/samba/users.conf` (format in the upstream README). More settings are in the Variables tab and are added in the app settings.
