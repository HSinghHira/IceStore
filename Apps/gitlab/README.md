---
site: https://about.gitlab.com
source: https://gitlab.com/gitlab-org/gitlab
keywords: [git, devops, ci cd, code review, merge requests, issues, registry, GitHub, Gitea, Forgejo]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: GITLAB_ROOT_PASSWORD
    group: First start
    default: ""
    description: >-
      Root password for the first start instead of a random one. At least
      8 characters.
  - name: GITLAB_ROOT_EMAIL
    group: First start
    default: ""
    description: >-
      Email of the root account.
---

# GitLab CE

GitLab Community Edition is a complete DevOps platform in one container. Host Git repositories, review code in merge requests, plan with issues and boards, and build, test and deploy with GitLab CI/CD. It bundles its own PostgreSQL, Redis and web server.

## Features

- Git repositories with merge requests and code review
- Issues, boards, milestones and wikis
- Built-in CI/CD pipelines (add a GitLab Runner)
- Container and package registries
- Users, groups and fine-grained permissions

## How to use

1. Open GitLab CE from the your dashboard. The first start takes several minutes.
2. Sign in as root with the password in the file initial_root_password in the app's config folder.
3. Change the root password, then create your user, groups and projects.

## Before you install

GitLab needs at least 4 GB of memory. The address in `external_url` inside `GITLAB_OMNIBUS_CONFIG` must be how you open GitLab, like `http://192.168.1.20:7744`; leave `nginx['listen_port'] = 80` as it is. Git over SSH uses port 7745. The first root password is written to `initial_root_password` in the app's config folder and removed after 24 hours, so sign in and change it soon.
