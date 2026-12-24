---
source: https://github.com/mcarbonne/minimal-git-server
screenshots: [Repository menu]
keywords: [git, git server, ssh, repositories, version control, code hosting, GitHub, Gitea]
services:
  - { name: Help page, path: /, icon: info }
variables:
  - name: GIT_SSH_PORT
    group: Server
    default: "7506"
    description: >-
      The SSH port shown in clone addresses. Change it only when you
      publish SSH on another host port.
---

# Minimal Git Server

Minimal Git Server keeps your Git repositories on your own server and serves them over SSH, with nothing else to run. Sign in with ssh to get a small menu to list, create, rename and remove repositories, then clone and push as usual. A light choice when Gitea or GitLab is more than you need.

## Features

- Git over SSH with your own public keys
- Command menu: list, create, rename, remove and show repositories
- Easy to script: `ssh git@host -p 7506 create my_repo`
- Several isolated accounts with your own `config.yml`
- Help page with clone addresses and host key fingerprints

## How to use

1. Open Minimal Git Server from your dashboard to see your clone address.
2. On your computer run `ssh git@[ZIMAOS-IP-ADDRESS] -p 7506 create my_repo`.
3. Clone it with `git clone ssh://git@[ZIMAOS-IP-ADDRESS]:7506/srv/git/git/my_repo`.

## Before you install

**You must set `SSH_PUBLIC_KEYS` first**: paste your SSH public key (the one line in `~/.ssh/id_ed25519.pub`); several keys go one per line or with `;` between them. Without a key nobody can sign in, because there are no passwords. Set `GIT_HOSTNAME` to your ZimaOS IP, like `192.168.1.20`, so the clone addresses are right. SSH is on port 7506; the help page on `http://[ZIMAOS-IP-ADDRESS]:7505` shows the commands and the server's host key fingerprints. To run several accounts, put upstream's `config.yml` in `/DATA/AppData/minimal-git-server/data/`; it then replaces the settings above. Keys and accounts are read again on every restart.
