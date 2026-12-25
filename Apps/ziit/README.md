---
site: https://ziit.app
source: https://github.com/0PandaDEV/Ziit
keywords: [coding time, time tracking, statistics, developer, VS Code, JetBrains, WakaTime]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ZIIT_DISABLE_REGISTRATION
    group: Accounts
    default: "false"
    description: >-
      Set to true to stop new sign-ups.
  - name: ZIIT_ADMIN_KEY
    group: Accounts
    default: ""
    description: >-
      Password for the admin dashboard. Leave empty to use the one made for you (shown in the app log).
  - name: ZIIT_GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client ID for signing in with GitHub.
  - name: ZIIT_GITHUB_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client secret.
  - name: ZIIT_EPILOGUE_APP_ID
    group: Sign-in
    default: ""
    description: >-
      Epilogue app ID for signing in with Epilogue.
  - name: ZIIT_EPILOGUE_APP_SECRET
    group: Sign-in
    default: ""
    description: >-
      Epilogue app secret.
  - name: ZIIT_TRUST_PROXY
    group: Server
    default: "1"
    description: >-
      Number of reverse proxies in front of Ziit (the app's own gateway counts as one).
---

# Ziit

Ziit is a coding time tracker you host yourself, like WakaTime. Install the extension in VS Code or a JetBrains editor and Ziit shows how long you code each day, on which projects, in which languages and files. PostgreSQL with TimescaleDB runs inside the app.

## Features

- Daily, weekly and yearly coding time
- Time by project, language, editor, file and OS
- Leaderboard for everyone on your server
- Import from WakaTime and WakAPI
- VS Code and JetBrains extensions

## How to use

1. Open Ziit and make your account.
2. Copy your API key from the settings page.
3. Install the Ziit extension in your editor and paste the server address and key.

## Before you install

Make your account on the first visit, then copy your API key into the Ziit extension in your editor. GitHub sign-in needs `PUBLIC_URL` set to the address you open Ziit at.
