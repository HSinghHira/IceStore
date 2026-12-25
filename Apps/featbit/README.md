---
site: https://www.featbit.co/
source: https://github.com/featbit/featbit
screenshots: [Feature flags, Targeting rules, Experiments]
keywords: [feature flags, feature toggles, A/B testing, experiments, rollouts, LaunchDarkly, Unleash]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: LOGGING__LOGLEVEL__DEFAULT
    group: Server
    default: "Information"
    description: >-
      How much the API writes to the log (Warning
---

# FeatBit

FeatBit is an open source feature flag service. Wrap new code in a flag, then turn it on for some users, a percentage of people or everyone, from a web page, without shipping a new release. It has targeting rules, A/B experiments, an audit log and SDKs for many languages. PostgreSQL runs inside this one app.

## Features

- Feature flags with targeting rules and segments
- Percentage rollouts and A/B experiments
- SDKs for JavaScript, .NET, Java, Python, Go and more
- Live updates to apps over WebSockets
- Projects, environments, teams and an audit log

## How to use

1. Open the app log. The CREDENTIALS box shows the admin email and password.
2. Sign in and make your first flag.
3. Point your SDK at the evaluation server: http://[ZIMAOS-IP-ADDRESS]:7824/eval, with the key from the environment settings.

## Before you install

The admin email and password are made on the first start and shown in the CREDENTIALS box in the app log.
