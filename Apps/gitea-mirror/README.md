---
site: https://github.com/RayLabsHQ/gitea-mirror
source: https://github.com/RayLabsHQ/gitea-mirror
screenshots: [Dashboard, Repositories, Configuration]
keywords: [gitea, forgejo, github, mirror, backup, git, gitlab, codeberg]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: GITHUB_USERNAME
    group: GitHub
    default: ""
    description: >-
      Your GitHub user name.
  - name: GITHUB_TOKEN
    group: GitHub
    default: ""
    description: >-
      A GitHub personal access token.
  - name: GITEA_URL
    group: Gitea
    default: ""
    description: >-
      Your Gitea or Forgejo address, like http://[ZIMAOS-IP-ADDRESS]:3000
  - name: GITEA_TOKEN
    group: Gitea
    default: ""
    description: >-
      A Gitea or Forgejo access token.
  - name: GITEA_USERNAME
    group: Gitea
    default: ""
    description: >-
      Your Gitea user name.
  - name: GITEA_ORGANIZATION
    group: Gitea
    default: ""
    description: >-
      The Gitea organization that gets the mirrors.
  - name: GITEA_MIRROR_INTERVAL
    group: Sync
    default: "8h"
    description: >-
      How often Gitea pulls from the source.
  - name: AUTO_MIRROR_STARRED
    group: Sync
    default: "false"
    description: >-
      true mirrors your starred repos too.
  - name: AUTH_ALLOW_SIGNUP
    group: Security
    default: ""
    description: >-
      false stops new sign-ups after your account exists.
  - name: BETTER_AUTH_URL
    group: Security
    default: ""
    description: >-
      The address you open Gitea Mirror at, when it is behind a domain.
  - name: BETTER_AUTH_TRUSTED_ORIGINS
    group: Security
    default: ""
    description: >-
      Other addresses allowed to sign in, comma separated.
---

# Gitea Mirror

Gitea Mirror copies repositories from GitHub, GitLab and Codeberg into your own Gitea or Forgejo, and keeps them in sync. Mirror your own repos, your starred repos and whole organizations, with issues, releases and wikis.

## Features

- Mirrors from GitHub, GitLab and Codeberg
- Your repos, starred repos and organizations
- Issues, pull requests, releases, labels and wikis too
- Syncs on a schedule
- Keeps a copy when the source is deleted
- A dashboard with activity and errors

## How to use

1. Open Gitea Mirror from the your dashboard and make your account.
2. Add your GitHub token and your Gitea address and token.
3. Pick what to mirror and start.

## Before you install

Nothing needs to be set. Make your account on the first page. You need a GitHub token and a Gitea or Forgejo token; they can be typed in the app, or set as variables (Variables tab). Secrets are made on first start and kept in the data folder.
