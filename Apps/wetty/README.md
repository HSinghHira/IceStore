---
site: https://butlerx.github.io/wetty/
source: https://github.com/butlerx/wetty
screenshots: [Terminal]
keywords: [terminal, ssh, web terminal, shell, console, xterm, PuTTY, ttyd]
services:
  - { name: Terminal, path: /, icon: monitor }
variables:
  - name: SSHUSER
    group: SSH
    default: ""
    description: >-
      A fixed user name, so only the password is asked. Leave it out to be asked for both.
  - name: SSHAUTH
    group: SSH
    default: "password"
    description: >-
      How to sign in over SSH. Use publickey,password to try a key first.
  - name: SSHKEY
    group: SSH
    default: ""
    description: >-
      Path inside the container to a private key for password-less sign-in. Only use it on a trusted network.
  - name: COMMAND
    group: SSH
    default: "login"
    description: >-
      The command to run after sign-in instead of the user's shell.
  - name: TITLE
    group: Page
    default: "WeTTY - The Web Terminal Emulator"
    description: >-
      The browser tab title.
  - name: BASE
    group: Page
    default: "/"
    description: >-
      Serve WeTTY under a sub path, like /wetty, for a reverse proxy. Never /ssh/anything.
  - name: TRANSPORT
    group: Page
    default: "auto"
    description: >-
      auto tries a WebSocket, then falls back to server-sent events. Set websocket or sse to force one.
  - name: FRAMEANCESTORS
    group: Page
    default: ""
    description: >-
      Comma-separated sites allowed to show WeTTY in an iframe (a dashboard, for example).
  - name: ALLOWIFRAME
    group: Page
    default: "false"
    description: >-
      Set to true to let any site embed WeTTY. Prefer FRAMEANCESTORS.
  - name: PINGINTERVAL
    group: Connection
    default: "3000"
    description: >-
      Milliseconds between heartbeat pings to the browser.
  - name: PINGTIMEOUT
    group: Connection
    default: "7000"
    description: >-
      Milliseconds to wait for a heartbeat answer before the session counts as lost. Raise it on slow links.
---

# WeTTY

WeTTY (Web + TTY) gives you a full terminal in a browser tab. It opens an SSH session to your ZimaOS box (or any other computer you name) and shows it with xterm.js over a WebSocket, so you can run commands from a laptop, tablet or phone without an SSH app.

## Features

- Full terminal emulation with xterm.js (colours, mouse, resize)
- Signs in over SSH with your normal user name and password
- Connects to your ZimaOS box by default, or any host you set
- WebSocket with a fallback for proxies that block it
- Open `http://[ZIMAOS-IP-ADDRESS]:7600/ssh/<user>` to fill in the user name

## How to use

1. Set `ALLOWEDORIGINS` to `http://[ZIMAOS-IP-ADDRESS]:7600` with your ZimaOS IP before you install.
2. Open WeTTY from your dashboard.
3. Type your SSH user name and password.

## Before you install

**You must set `ALLOWEDORIGINS` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7600`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7600`. WeTTY only opens terminals for pages loaded from the addresses listed there; add your https domain with a comma if you use a reverse proxy.

WeTTY signs in over SSH, so SSH must be on for the box. `SSHHOST` is `172.17.0.1`, which is the host itself as seen from Docker's default network; change it to reach another computer. Anyone who can open the page still needs a valid SSH login. More settings are in the Variables tab; add them in the app settings.
