---
site: https://coder.com/docs/code-server
source: https://github.com/coder/code-server
screenshots: [Editor, Welcome page]
keywords: [code editor, ide, vs code, programming, terminal, remote development, GitHub Codespaces, Gitpod]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The sign-in password. Leave it out to use the one made on the first start (shown in the CREDENTIALS box).
  - name: HASHED_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      An argon2 hash of the password, used instead of PASSWORD when set.
  - name: CS_DISABLE_GETTING_STARTED_OVERRIDE
    group: Features
    default: ""
    description: >-
      Set to 1 to hide the code-server getting started page.
  - name: SERVICE_URL
    group: Extensions
    default: "https://open-vsx.org/vscode/gallery"
    description: >-
      Address of the extension marketplace's gallery API.
  - name: ITEM_URL
    group: Extensions
    default: "https://open-vsx.org/vscode/item"
    description: >-
      Address of the extension marketplace's item pages.
---

# code-server

code-server runs Visual Studio Code on your server, so you can write code from any browser, on a laptop, a tablet or a borrowed computer. Your projects, extensions and terminal stay on the server.

## Features

- The full VS Code editor in the browser
- Terminal on the server, with git and sudo
- Install extensions from the Open VSX marketplace
- Settings, themes and keyboard shortcuts like the desktop app
- Works on tablets and phones

## How to use

1. Open code-server from your dashboard.
2. Sign in with the password from the app's logs.
3. Open a folder in your home folder and start coding.

## Before you install

Nothing needs to be set. On the first start the app makes a sign-in password and shows it in the app's logs, in the box marked CREDENTIALS. Everything you make is kept in the app's home folder. Some browser features only work over https, so for those put a reverse proxy with your own domain in front of the port.
