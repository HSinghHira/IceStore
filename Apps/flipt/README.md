---
site: https://www.flipt.io
source: https://github.com/flipt-io/flipt
keywords: [feature flags, feature toggles, git, devops, LaunchDarkly]
screenshots: [Flags]
services:
  - { name: Web UI, path: /, icon: globe }
  - { name: REST API, path: /api/v2, icon: server }
variables:
  - name: FLIPT_STORAGE_DEFAULT_REMOTE
    group: Git sync
    default: ""
    description: >-
      A Git repository to push your flags to and pull them from, like
      https://github.com/you/flags.git. Leave it out to keep them only on ZimaOS.
  - name: FLIPT_STORAGE_DEFAULT_BRANCH
    group: Git sync
    default: "main"
    description: >-
      The Git branch your flags are kept on.
  - name: FLIPT_STORAGE_DEFAULT_POLL_INTERVAL
    group: Git sync
    default: "30s"
    description: >-
      How often Flipt pulls changes from the remote repository.
  - name: FLIPT_AUTHENTICATION_REQUIRED
    group: Sign-in
    default: "false"
    description: >-
      Set to true to require sign-in. You must also turn on a sign-in method
      (token, GitHub or OIDC); see the Flipt authentication guide.
  - name: FLIPT_CORS_ENABLED
    group: Server
    default: "false"
    description: >-
      Set to true so browser apps on other addresses can read flags.
  - name: FLIPT_CORS_ALLOWED_ORIGINS
    group: Server
    default: "*"
    description: >-
      Addresses allowed when CORS is on, separated by spaces.
  - name: FLIPT_META_TELEMETRY_ENABLED
    group: Server
    default: "true"
    description: >-
      Set to false to stop sending anonymous usage numbers to Flipt.
  - name: FLIPT_META_CHECK_FOR_UPDATES
    group: Server
    default: "true"
    description: >-
      Set to false to stop checking for new versions.
  - name: FLIPT_LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      DEBUG, INFO, WARN or ERROR.
---

# Flipt

Flipt is a feature flag server. Turn features on and off, roll them out to some of your users, or run tests, without shipping new code. Every change is saved as a Git commit, so you can review it and roll it back like code.

## Features

- Boolean and variant flags, segments, rules and percentage rollouts
- Every change is a Git commit; push to GitHub, GitLab or Gitea if you like
- Web page to manage flags, plus REST and gRPC APIs
- SDKs for Go, Node, Python, Java, Ruby, .NET, browsers and phones
- OpenFeature support

## How to use

1. Open the app. The web page opens straight away.
2. Create a flag in the default namespace and switch it on.
3. Point your app's Flipt SDK at `http://[ZIMAOS-IP-ADDRESS]:7314` (or the gRPC port 7315) and read the flag.

## Before you install

Nothing needs to be set first. Flipt opens at `http://[ZIMAOS-IP-ADDRESS]:7314` with no sign-in, so anyone on your network can change flags; the [authentication guide](https://docs.flipt.io/v2) shows how to add it. Upstream's image keeps flags in memory; this app keeps them in a Git folder in `/DATA/AppData/flipt/data` instead, so they survive restarts. To push them to your own Git server, set `FLIPT_STORAGE_DEFAULT_REMOTE`. That and the other settings are in the Variables tab and are added in the app settings. The app is ready a few seconds after it starts.
