---
site: https://forgejo.org/
source: https://codeberg.org/forgejo/forgejo
screenshots: [A repository with code search, Reviewing a pull request, The issue list, Contributor graphs]
keywords: [git, forge, code hosting, Gitea, GitHub alternative, CI, pull requests, package registry]
variables:
  - name: FORGEJO__service__DISABLE_REGISTRATION
    group: Users
    default: "false"
    description: >-
      Set to true to stop new people signing up after you make your own
      account.
  - name: FORGEJO__mailer__ENABLED
    group: Email
    default: "false"
    description: >-
      Set to true to send email, with the FORGEJO__mailer__ settings
      below.
  - name: FORGEJO__mailer__SMTP_ADDR
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp.example.com.
  - name: FORGEJO__mailer__SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Your mail server's port.
  - name: FORGEJO__mailer__FROM
    group: Email
    default: ""
    description: >-
      The address emails come from.
  - name: FORGEJO__mailer__USER
    group: Email
    default: ""
    description: >-
      Your mail server user name.
  - name: FORGEJO__mailer__PASSWD
    group: Email
    default: ""
    description: >-
      Your mail server password.
---

# Forgejo

Forgejo is a light, community-run Git server. Keep your code at home with pull requests, issues, a wiki, package registries and Actions, run by a non-profit and free of any company's control.

## Features

- Git over HTTP and SSH, with LFS
- Pull requests with code review, issues, labels, milestones and projects
- Forgejo Actions, close to GitHub Actions workflows
- Package registry for Docker, npm, PyPI, Maven and more
- Mirror repositories from GitHub, GitLab and other forges
- Organizations, teams, wikis and webhooks

## How to use

1. Open Forgejo from the your dashboard. You see the setup page first.
2. Keep SQLite as the database. Check that Server Domain and Forgejo Base URL show your ZimaOS address.
3. Open Administrator account settings at the bottom, make the admin and click Install Forgejo.
4. Click + and New repository, then push your code.

## Before you install

Forgejo opens on its setup page. Open it right after installing, keep SQLite, set the Base URL to `http://[ZIMAOS-IP-ADDRESS]:7577/` and make the admin account at the bottom of the page; until you do, anyone on your network can. Git over SSH uses port 7578. The app starts in under a minute.
