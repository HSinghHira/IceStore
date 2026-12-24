---
site: https://scm-manager.org
source: https://github.com/scm-manager/scm-manager
screenshots: [Repository source browser]
keywords: [git, mercurial, subversion, svn, code hosting, pull requests, GitHub, GitLab]
services:
  - { name: Web page, path: /scm/, icon: globe }
---

# SCM-Manager

SCM-Manager hosts your code repositories on your own server. It speaks Git, Mercurial and Subversion, and adds users, groups, permissions, pull requests and a plugin center through one web page.

## Features

- Git, Mercurial and Subversion in one place
- Users, groups and fine-grained permissions
- Pull requests with reviews
- Source browser, history and diffs
- Plugin center for more features

## How to use

1. Open SCM-Manager from the your dashboard.
2. Type the start-up token from the app's logs and create the admin account.
3. Create a repository and push your code to it.

## Before you install

On the first start SCM-Manager writes a one-time initialization token to its logs. Open http://[ZIMAOS-IP-ADDRESS]:7702/scm/, type that token and make your admin account. Repositories are reached at http://[ZIMAOS-IP-ADDRESS]:7702/scm/repo/... for git clone and push. The first start takes about two minutes.
