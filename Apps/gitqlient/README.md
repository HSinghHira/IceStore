---
site: https://github.com/francescmm/GitQlient
source: https://github.com/linuxserver/docker-gitqlient
screenshots: [History graph, Branch menu, Start screen]
keywords: [gitqlient, git, git client, version control, qgit]
variables:
  - name: CUSTOM_USER
    group: Login
    default: "zima"
    description: >-
      The username for the web desktop.
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start, shown
      in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# GitQlient

GitQlient is a multi-platform Git client, first forked from QGit, with a branch graph, diff views and tools for everyday Git work. This app runs the desktop version of GitQlient on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Branch graph and history
- Side-by-side diffs and blame
- Commit stash and merge
- Several repositories in tabs
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7865 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Open or clone a repository in the home folder.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7865` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
