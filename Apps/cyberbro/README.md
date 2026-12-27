---
site: https://github.com/stanfrbd/cyberbro
source: https://github.com/kasmtech/workspaces-images
keywords: [cyberbro, threat intelligence, ioc, osint, security, virustotal]
variables:
  - name: VNC_PW
    group: Login
    default: ""
    description: >-
      The password for the user kasm_user. Leave it out to use the one
      made on first start, shown in the CREDENTIALS box.
  - name: VNC_RESOLUTION
    group: Desktop
    default: "1280x720"
    description: >-
      The starting size of the desktop, like 1920x1080. The browser tab
      can resize it.
  - name: MAX_FRAME_RATE
    group: Desktop
    default: "24"
    description: >-
      The highest number of frames per second sent to the browser.
  - name: APP_ARGS
    group: Desktop
    default: ""
    description: >-
      Extra command-line options for the app that starts with the
      desktop.
---

# Cyberbro

Cyberbro checks indicators of compromise. Paste text with IP addresses, domains, URLs or file hashes, and it looks each one up in many threat intelligence sources and shows the results together. This app runs it in a Linux desktop on your home server, shown in a browser tab.

## Features

- Finds IPs, domains, URLs and hashes in any text
- Looks them up in many threat intelligence sources
- One report for all results
- Runs in its own browser on the desktop
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8170 and accept the certificate warning.
3. Sign in as kasm_user with the password from the CREDENTIALS box.
4. Paste text with indicators into Cyberbro and run the analysis.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8170` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `kasm_user` and the password is in the app's logs in the box marked CREDENTIALS. Files in the desktop's home folder are kept in /DATA/AppData/cyberbro/home.
