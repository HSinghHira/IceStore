---
site: https://gofeatureflag.org
source: https://github.com/thomaspoignant/go-feature-flag
keywords: [feature flags, feature toggles, OpenFeature, A/B testing, rollout, LaunchDarkly, Unleash, Flagsmith]
services:
  - { name: Swagger API page, path: /swagger/, icon: code }
  - { name: Health, path: /health, icon: check }
variables:
  - name: AUTHORIZEDKEYS_EVALUATION
    group: API keys
    default: ""
    description: >-
      Comma-separated API keys your apps must send to evaluate flags. Blank
      lets anyone on your network evaluate flags.
  - name: AUTHORIZEDKEYS_ADMIN
    group: API keys
    default: ""
    description: >-
      Comma-separated API keys for the admin endpoints (like forcing a flag
      refresh). Blank turns the admin endpoints off.
  - name: POLLINGINTERVAL
    group: Flags
    default: "60000"
    description: >-
      How often the flags are read again, in milliseconds.
  - name: FILEFORMAT
    group: Flags
    default: "yaml"
    description: >-
      Format of the flag file: yaml, json or toml.
  - name: SWAGGER_HOST
    group: Server
    default: ""
    description: >-
      Address shown on the Swagger page, like 192.168.1.20:7654, so its
      "Try it out" buttons reach this server from another device.
  - name: LOGLEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
---

# GO Feature Flag

GO Feature Flag turns features of your apps on and off without a new release. You write your flags in one YAML file; the relay proxy reads it and answers your apps through the OpenFeature SDKs (Go, JavaScript, Java, Python, .NET, Swift, Kotlin, PHP, Ruby ...). Roll out to a percentage of users, target by user attributes, schedule changes and run A/B tests. There is no web UI: flags live in a file you can keep in Git.

## Features

- Feature flags in a YAML, JSON or TOML file
- Percentage rollouts, targeting rules, scheduled and progressive rollouts, A/B tests
- OpenFeature and OFREP API for many languages
- Flags from a file, HTTP, GitHub, GitLab, S3, Redis, MongoDB and more
- Exports evaluation data and sends change notifications (Slack, webhooks)

## How to use

1. Put a flags.yaml in the app's goff folder.
2. Point your app's OpenFeature GO Feature Flag provider at `http://[ZIMAOS-IP-ADDRESS]:7654`.
3. Open `http://[ZIMAOS-IP-ADDRESS]:7654/swagger/` to try the API.

## Before you install

This is the relay proxy only: there is no web page to edit flags. Put your flags in `flags.yaml` in `/DATA/AppData/go-feature-flag/goff`, for example:

```yaml
test-flag:
  variations:
    my-new-feature: true
    my-old-feature: false
  defaultRule:
    percentage:
      my-new-feature: 20
      my-old-feature: 80
```

It is read again every minute. Until the file is there, every flag answers its default value. To read flags from GitHub, S3 or another place instead, change `RETRIEVERS_0_KIND` and `RETRIEVERS_0_PATH` (see the upstream retriever docs), or put a full `goff-proxy.yaml` in the same folder. Without `AUTHORIZEDKEYS_EVALUATION` anyone on your network can read your flags.
