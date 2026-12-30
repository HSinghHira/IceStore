---
site: https://vscodium.com
source: https://github.com/linuxserver/docker-vscodium-web
screenshots: [Editor]
keywords: [VS Code, VSCodium, code editor, IDE, code-server, web IDE, developer, Open VSX]
variables:
  - name: SUDO_PASSWORD
    group: Terminal
    default: ""
    description: >-
      A password for sudo in the terminal.
  - name: CODE_ARGS
    group: Editor
    default: ""
    description: >-
      Extra command line options for the editor.
---

# VSCodium Web

VSCodium Web is the browser version of VSCodium, the community build of VS Code without Microsoft's telemetry and branding. Open it from any computer and edit the code on your server with its terminal, Git, extensions from Open VSX and the same editor you know from the desktop. This is LinuxServer.io's image.

## Features

- The VS Code editor in the browser, without telemetry
- Built-in terminal on your server
- Git with your SSH key from /config/.ssh
- Extensions from the Open VSX registry
- Settings and extensions kept in /config
- Optional connection token for sign-in

## How to use

1. Before you install, set CONNECTION_TOKEN to a long secret of your own.
2. Open http://[ZIMAOS-IP-ADDRESS]:8635/?tkn=your-token in your browser, with your token in place of your-token.
3. Open a folder in /config/workspace and start coding.

## Before you install

Without CONNECTION_TOKEN anyone on your network can open the editor and its terminal. Set one before you install. Some editor features work best over https. Put it behind a reverse proxy with https for daily use. More settings are in the Variables tab; add them in the app settings.
