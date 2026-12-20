---
site: https://guacamole.apache.org/
source: https://github.com/apache/guacamole-client
keywords: [remote desktop, rdp, vnc, ssh, remote access, TeamViewer]
screenshots: [A desktop and a terminal side by side, Home screen with recent connections]
services:
  - { name: Web App, path: /guacamole/, icon: monitor }
variables:
  - name: GUACADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The guacadmin password set on the first start. Empty
      makes one for you (shown in the logs). It is only set
      while guacadmin still has the default password.
---

# Guacamole

Apache Guacamole is a clientless remote desktop gateway. Reach your Windows, Linux and Mac machines over RDP, VNC, SSH, Telnet or Kubernetes from any web browser, with no software to install on the device you sit at. This all-in-one build has guacd, the web app and PostgreSQL in one container, and this app gives the guacadmin account its own password.

## Features

- RDP, VNC, SSH, Telnet and Kubernetes in the browser
- No plugins or client software needed
- Users, groups and per-connection permissions
- Clipboard, file transfer, audio and printing over RDP
- Session recording and connection history
- Two-factor sign-in, LDAP and single sign-on extensions

## How to use

1. Open the app's logs and find the box marked CREDENTIALS.
2. Open the app and sign in as guacadmin with that password.
3. Under Settings, Connections, add a computer to reach over RDP, VNC or SSH.

## Before you install

The guacadmin password is in the app's logs (the box marked CREDENTIALS). Add your computers as connections inside Guacamole after you sign in.

Guacamole opens your other computers from the browser, so use a strong password and turn on two-factor codes (auth-totp is on by default) before you reach it from outside your home.
