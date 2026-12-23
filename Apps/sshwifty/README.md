---
site: https://github.com/nirui/sshwifty
source: https://github.com/nirui/sshwifty
screenshots: [SSH session]
keywords: [ssh, telnet, terminal, web terminal, ssh client, remote access, console, PuTTY]
variables:
  - name: SSHWIFTY_PRESETS
    group: Servers
    default: ""
    description: >-
      Saved servers everyone sees, as JSON, like
      [{"Title":"Router","Type":"SSH","Host":"192.168.1.1:22","Meta":{"User":"admin"}}].
  - name: SSHWIFTY_ONLYALLOWPRESETREMOTES
    group: Servers
    default: ""
    description: >-
      Set to yes so only the servers in SSHWIFTY_PRESETS can be reached.
  - name: SSHWIFTY_DIALTIMEOUT
    group: Servers
    default: "10"
    description: >-
      How many seconds Sshwifty tries to reach a server before it gives up.
  - name: SSHWIFTY_SOCKS5
    group: Proxy
    default: ""
    description: >-
      A SOCKS5 proxy to connect through, like 192.168.1.5:1080. Leave it out
      to connect directly.
  - name: SSHWIFTY_SOCKS5_USER
    group: Proxy
    default: ""
    description: >-
      The SOCKS5 proxy user name, if it needs one.
  - name: SSHWIFTY_SOCKS5_PASSWORD
    group: Proxy
    default: ""
    description: >-
      The SOCKS5 proxy password, if it needs one.
  - name: SSHWIFTY_HOSTNAME
    group: Server
    default: ""
    description: >-
      Answer only requests for this host name, like ssh.example.com. Leave it
      out to answer every address.
  - name: SSHWIFTY_SERVERMESSAGE
    group: Server
    default: ""
    description: >-
      A short message shown on the Sshwifty home page.
  - name: SSHWIFTY_DOCKER_TLSCERT
    group: Server
    default: ""
    description: >-
      The text of a TLS certificate (PEM) to serve the page over https. Set
      SSHWIFTY_DOCKER_TLSCERTKEY with it.
  - name: SSHWIFTY_DOCKER_TLSCERTKEY
    group: Server
    default: ""
    description: >-
      The text of the TLS certificate's private key (PEM).
---

# Sshwifty

Sshwifty is a terminal in a web page. Open it from any browser and connect to your servers, routers and switches over SSH or Telnet, without installing anything on the device you are using.

## Features

- SSH and Telnet from any browser, phone or tablet
- Password, private key and keyboard-interactive SSH sign-in
- Checks SSH host fingerprints
- Several sessions side by side in tabs
- Saved connections kept in your browser
- Optional page password and preset servers

## How to use

1. Open Sshwifty from your dashboard.
2. Type the page password if you set one.
3. Press the **+** button, pick SSH or Telnet, type the server address and sign in.

## Before you install

Type a password in `SSHWIFTY_SHAREDKEY` so only you can use the page. If you leave it empty, anyone on your network can open Sshwifty (they still need the SSH login of each server). Sshwifty keeps nothing on the server: saved connections stay in your browser. Preset servers, a SOCKS5 proxy and https are optional and listed in the Variables tab; add them in the app settings.
