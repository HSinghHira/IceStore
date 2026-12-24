---
site: https://www.gerritcodereview.com
source: https://github.com/GerritCodeReview/gerrit
screenshots: [Side-by-side diff]
keywords: [code review, git, git hosting, pull requests, version control, GitHub, GitLab, Phabricator]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: GERRIT_SSH_ADDRESS
    group: Server
    default: ""
    description: >-
      Address shown in SSH clone commands, like git.example.com:29418. Blank
      uses the host of CANONICAL_WEB_URL and port 7663.
  - name: HTTPD_LISTEN_URL
    group: Server
    default: ""
    description: >-
      Gerrit's httpd.listenUrl, like proxy-https://*:8080/ when Gerrit is
      behind an HTTPS reverse proxy. Blank keeps http://*:8080/.
---

# Gerrit

Gerrit is a web-based code review tool built on Git. Every commit you push becomes a change that others review line by line, vote on and only then submit to the branch. It hosts your repositories, with fine-grained access rights, over SSH and HTTP. This is upstream's official image with its out-of-the-box setup, made for trying Gerrit, small teams and staging.

## Features

- Line-by-line code review with votes (Code-Review, Verified)
- Git hosting over SSH and HTTP
- Fine-grained access rights per project and branch
- Plugins (download commands, replication, webhooks, CI hooks)
- Works with Jenkins, Zuul and other CI

## How to use

1. Set CANONICAL_WEB_URL to your ZimaOS IP before installing.
2. Open Gerrit, click Sign in and make the first account (it becomes the admin).
3. Add your SSH key under Settings, create a project and push a change to refs/for/main.

## Before you install

**You must set `CANONICAL_WEB_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7662/`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7662/`. Gerrit sends browsers there after sign-in.

The first start takes about 5 minutes (Gerrit sets up its site and search index). Upstream's out-of-the-box setup uses **DEVELOPMENT_BECOME_ANY_ACCOUNT** sign-in: anyone who can open the page can sign in as any account, and the first account made becomes the admin. That is fine on a home network for trying Gerrit; for real use change `auth.type` in `gerrit.config` (in the app's `etc` folder) to LDAP, HTTP (behind a sign-in proxy) or an OAuth plugin, then restart the app. SSH (git push and the gerrit ssh commands) is on port 7663, for example `git clone ssh://admin@[ZIMAOS-IP-ADDRESS]:7663/my-project`; the SSH host keys are made on the first start.
