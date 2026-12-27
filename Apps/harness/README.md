---
site: https://www.harness.io/open-source
source: https://github.com/harness/harness
keywords: [harness, gitness, git, code hosting, pipelines, ci, docker registry, GitHub, GitLab]
variables:
  - name: GITNESS_USER_SIGNUP_ENABLED
    group: Accounts
    default: "true"
    description: >-
      Set to false after you made your accounts, to stop others
      from signing up.
  - name: GITNESS_SSH_ENABLE
    group: Git
    default: "false"
    description: >-
      Set to true to clone over SSH on port 3022 (add the port in
      the app settings).
  - name: GITNESS_METRIC_ENABLED
    group: Server
    default: "true"
    description: >-
      Set to false to stop the anonymous usage report.
---

# Harness Open Source

Harness Open Source (formerly Gitness) is a developer platform with Git hosting, pull requests and code review, pipelines, cloud development environments and an artifact registry.

## Features

- Git repositories with pull requests and reviews
- Branch rules and code owners
- Pipelines written in YAML
- Artifact registry for Docker and other packages
- Import from GitHub and GitLab

## How to use

1. Set GITNESS_URL_BASE to http://your-ZimaOS-IP:7924 in the app settings.
2. Open http://[ZIMAOS-IP-ADDRESS]:7924 and click Sign up.
3. The first account you make is the admin.

## Before you install

Before you install, replace [ZIMAOS-IP-ADDRESS] in GITNESS_URL_BASE with your ZimaOS IP, so clone links work. Open the page and sign up right away; the first account is the admin. Pipelines that run in containers need Docker access, which this app does not have.
