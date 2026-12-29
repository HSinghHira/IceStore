---
site: https://gitbucket.github.io
source: https://github.com/gitbucket/gitbucket
screenshots: [Repository, Issues]
keywords: [git, git hosting, pull requests, issues, wiki, scala, GitHub, Gitea, GitLab]
services:
  - { name: Web page, path: /, icon: globe }
---

# GitBucket

GitBucket is a Git platform written in Scala that looks and works much like GitHub. Host public and private repositories, review pull requests, track issues and keep wikis. It runs as one Java app with its own embedded database, and plugins add more features.

## Features

- Public and private Git repositories over HTTP and SSH
- Pull requests with code review
- Issues, labels, milestones and wikis
- GitHub-compatible API for tools and scripts
- Plugins for extra features

## How to use

1. Open GitBucket from the your dashboard.
2. Sign in as root with the password root.
3. Change the root password, then create your users and repositories.

## Before you install

The first account is root with the password root: change it as soon as you sign in. Repositories, settings and the embedded database are kept in the app's data folder. Git over SSH uses port 7753; turn it on in System settings and set the SSH host to your ZimaOS IP.
