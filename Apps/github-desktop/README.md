---
site: https://desktop.github.com/
source: https://github.com/linuxserver/docker-github-desktop
keywords: [github desktop, git, git client, github, version control]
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

# GitHub Desktop

GitHub Desktop is GitHub's open-source app for working with Git repositories. You clone, commit, branch and open pull requests without typing Git commands. This app runs the desktop version of GitHub Desktop on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Clone repositories from GitHub
- See changes and commit them
- Branches merges and pull requests
- Works with any Git remote
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7864 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Sign in to GitHub and clone a repository into the home folder.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7864` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
