---
site: https://www.shellhub.io
source: https://github.com/shellhub-io/shellhub
screenshots: [Devices, Dark mode]
keywords: [SSH, remote access, IoT, device management, web terminal, NAT traversal, Teleport, jump host]
variables:
  - name: SHELLHUB_PUBLIC_URL
    group: Network
    default: ""
    description: >-
      Full address people reach the console at, when a reverse proxy with HTTPS is
      in front, for example https://shellhub.example.com.
  - name: SHELLHUB_PROXY_TRUSTED_IPS
    group: Network
    default: ""
    description: >-
      Addresses of reverse proxies in front of ShellHub, space separated CIDRs.
  - name: SHELLHUB_TELEMETRY
    group: Privacy
    default: "false"
    description: >-
      true sends ShellHub's anonymous usage data.
  - name: SHELLHUB_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      Log level (error, warn, info, debug).
  - name: SHELLHUB_SESSION_KEEPALIVE_TIMEOUT
    group: Sessions
    default: "5m"
    description: >-
      How long an idle SSH session is kept.
---

# ShellHub

ShellHub is a central SSH gateway for remote access to Linux devices, servers and IoT boxes, even behind NAT and firewalls. Install the small ShellHub agent on each device; it connects out to your ShellHub server, and you open a shell in the browser or with any SSH client. Manage devices in namespaces, share them with your team, and record and replay sessions.

## Features

- SSH to devices behind NAT and firewalls
- Web terminal in the browser
- Any SSH client, with public keys
- Namespaces and team members
- Session recording and playback
- Firewall rules and device tags

## How to use

1. Set SHELLHUB_DOMAIN to your ZimaOS IP address, then open /setup and create the admin account.
2. Add a device with the install command the console shows, run on that device.
3. Accept the device and open a terminal, or SSH to it on port 8485.

## Before you install

Set SHELLHUB_DOMAIN to your ZimaOS IP address before you add devices. Replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address. Open /setup right after you install to create the admin account.
