---
site: https://woodpecker-ci.org
source: https://github.com/woodpecker-ci/woodpecker
screenshots: [Repositories]
keywords: [CI, CD, continuous integration, pipelines, Drone, GitHub Actions, Jenkins, Gitea, Forgejo]
variables:
  - name: WOODPECKER_GITEA
    group: Gitea
    default: ""
    description: >-
      true to sign in with Gitea.
  - name: WOODPECKER_GITEA_URL
    group: Gitea
    default: ""
    description: >-
      Address of your Gitea, e.g. http://192.168.1.10:3000.
  - name: WOODPECKER_GITEA_CLIENT
    group: Gitea
    default: ""
    description: >-
      OAuth client ID from Gitea.
  - name: WOODPECKER_GITEA_SECRET
    group: Gitea
    default: ""
    description: >-
      OAuth client secret from Gitea.
  - name: WOODPECKER_FORGEJO
    group: Forgejo
    default: ""
    description: >-
      true to sign in with Forgejo.
  - name: WOODPECKER_FORGEJO_URL
    group: Forgejo
    default: ""
    description: >-
      Address of your Forgejo.
  - name: WOODPECKER_FORGEJO_CLIENT
    group: Forgejo
    default: ""
    description: >-
      OAuth client ID from Forgejo.
  - name: WOODPECKER_FORGEJO_SECRET
    group: Forgejo
    default: ""
    description: >-
      OAuth client secret from Forgejo.
  - name: WOODPECKER_GITHUB
    group: GitHub
    default: ""
    description: >-
      true to sign in with GitHub.
  - name: WOODPECKER_GITHUB_CLIENT
    group: GitHub
    default: ""
    description: >-
      OAuth app client ID from GitHub.
  - name: WOODPECKER_GITHUB_SECRET
    group: GitHub
    default: ""
    description: >-
      OAuth app client secret from GitHub.
  - name: WOODPECKER_GITLAB
    group: GitLab
    default: ""
    description: >-
      true to sign in with GitLab.
  - name: WOODPECKER_GITLAB_URL
    group: GitLab
    default: ""
    description: >-
      Address of your GitLab.
  - name: WOODPECKER_GITLAB_CLIENT
    group: GitLab
    default: ""
    description: >-
      OAuth application ID from GitLab.
  - name: WOODPECKER_GITLAB_SECRET
    group: GitLab
    default: ""
    description: >-
      OAuth application secret from GitLab.
  - name: WOODPECKER_OPEN
    group: Access
    default: "false"
    description: >-
      true lets any forge user sign up.
  - name: WOODPECKER_MAX_WORKFLOWS
    group: Agent
    default: "1"
    description: >-
      Pipelines the built-in agent runs at the same time.
  - name: WOODPECKER_AGENT_SECRET
    group: Agent
    default: ""
    description: >-
      Shared secret for extra agents on other machines. Blank uses the one made on
      the first start (shown in the app logs).
  - name: WOODPECKER_LOG_LEVEL
    group: Advanced
    default: "info"
    description: >-
      debug, info, warn or error.
---

# Woodpecker CI

Woodpecker is a lightweight continuous integration engine. Add a .woodpecker.yaml to a repository and every push, pull request or tag runs its steps in containers, with matrix builds, services, secrets, cron jobs and plugins for deploying and publishing. This app runs the Woodpecker server with one built-in agent that runs pipelines on this machine's Docker, and a secret between them made for this install.

## Features

- Pipelines as YAML in your repository
- Every step runs in its own container
- Works with Gitea, Forgejo, GitHub, GitLab and Bitbucket
- Secrets, cron jobs, matrix builds and services
- Large plugin catalogue for deploys and notifications
- Server and agent in one app, tiny resource use

## How to use

1. In your forge (for example Gitea or Forgejo), create an OAuth app with the redirect URL http://[ZIMAOS-IP-ADDRESS]:8441/authorize.
2. In the app settings, replace [ZIMAOS-IP-ADDRESS] in WOODPECKER_HOST, add the forge variables (for Gitea WOODPECKER_GITEA=true, WOODPECKER_GITEA_URL, WOODPECKER_GITEA_CLIENT and WOODPECKER_GITEA_SECRET) and your user name in WOODPECKER_ADMIN, then restart.
3. Open the app, sign in with your forge account and enable a repository.

## Before you install

Woodpecker needs a forge to sign in: Gitea, Forgejo, GitHub, GitLab or Bitbucket. Create an OAuth app there first, with the redirect URL http://[ZIMAOS-IP-ADDRESS]:8441/authorize. Open the app settings. In WOODPECKER_HOST replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP, and add your forge settings (see the Variables tab, for example WOODPECKER_GITEA=true, WOODPECKER_GITEA_URL, WOODPECKER_GITEA_CLIENT and WOODPECKER_GITEA_SECRET). The built-in agent runs pipeline steps as containers on this machine's Docker, so only enable repositories you trust.
