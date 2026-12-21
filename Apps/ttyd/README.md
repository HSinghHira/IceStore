---
site: https://tsl0922.github.io/ttyd/
source: https://github.com/tsl0922/ttyd
keywords: [terminal, shell, web terminal, ssh, command line]
screenshots: [vim and a shell in the browser]
services:
  - { name: Terminal, path: /, icon: code }
variables:
  - name: TTYD_WRITABLE
    group: Terminal
    default: "true"
    description: >-
      false makes the terminal read-only: people can watch but
      not type.
  - name: TTYD_SHELL
    group: Terminal
    default: "bash"
    description: >-
      The program ttyd runs, with its options (for example
      bash -l, or ssh user@192.168.1.20 to open another
      machine).
  - name: TTYD_OPTIONS
    group: Terminal
    default: ""
    description: >-
      Other ttyd options, like -t fontSize=16 -t
      theme={"background":"black"}. See ttyd --help.
---

# ttyd

ttyd shares a terminal over the web. Open it in any browser and you get a full bash shell with colours, copy and paste, file upload (trzsz/ZMODEM) and a fast WebGL renderer. This app runs ttyd with a sign-in password made for each install, in its own container with a few everyday tools (curl, git, nano, ssh).

## Features

- A full terminal in any modern browser
- Sign-in with a user name and password
- Copy and paste, Unicode, CJK and emoji
- Fast xterm.js renderer with WebGL
- File transfer with trzsz or ZMODEM
- Read-only mode for showing a session

## How to use

1. Open the app's logs and find the box marked CREDENTIALS.
2. Open the app and sign in with that user name and password.
3. Use the shell. Keep files you want to keep in /root.

## Before you install

The terminal is a root shell inside this app's own container, not on ZimaOS itself. To work on another machine, run ssh from it (or set TTYD_SHELL to an ssh command).

The sign-in user name and password are in the app's logs (the box marked CREDENTIALS).
