---
site: https://meshcentral.com
source: https://github.com/Ylianst/MeshCentral
keywords: [remote desktop, remote access, rmm, device management, vnc, TeamViewer, AnyDesk]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ALLOW_NEW_ACCOUNTS
    group: Accounts
    default: "false"
    description: >-
      Set to true so anyone who can open the page can make an account.
  - name: WEBRTC
    group: Features
    default: "false"
    description: >-
      Set to true to let remote desktop use WebRTC for faster connections.
  - name: LOCAL_SESSION_RECORDING
    group: Features
    default: "true"
    description: >-
      Set to false to stop recording remote sessions.
  - name: TLS_OFFLOAD
    group: Reverse proxy
    default: "false"
    description: >-
      Set to true when an https reverse proxy in front of MeshCentral
      handles the certificate.
  - name: TRUSTED_PROXY
    group: Reverse proxy
    default: ""
    description: >-
      Addresses of reverse proxies whose forwarded headers MeshCentral
      trusts.
---

# MeshCentral

MeshCentral lets you manage your computers from a browser. Install its small agent on Windows, Linux or macOS machines and you get remote desktop, a terminal, file transfer and power control, all through your own server.

## Features

- Remote desktop in the browser
- Terminal and file manager on each device
- Device groups, users and permissions
- Wake-on-LAN, power control and Intel AMT
- Session recording and two-factor sign-in

## How to use

1. Open MeshCentral from the your dashboard and accept the certificate warning.
2. Create the first account; it becomes the administrator.
3. Add a device group, then download and install the agent on your computers.

## Before you install

**You must set `HOSTNAME` first.** Replace `CHANGEME_LAN_IP` with your ZimaOS IP, like `192.168.1.20`; the agents on your computers connect to that address. MeshCentral serves https with its own certificate, so open `https://[ZIMAOS-IP-ADDRESS]:7708` and accept the browser warning. The first account you create is the administrator; after that, new accounts are off. The first start takes about a minute.
