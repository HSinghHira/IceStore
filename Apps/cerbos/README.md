---
site: https://www.cerbos.dev/
source: https://github.com/cerbos/cerbos
keywords: [authorization, access control, permissions, RBAC, ABAC, policy engine, OPA]
variables:
  - name: CERBOS_LOG_LEVEL
    group: Server
    default: ""
    description: >-
      How much to log: DEBUG, INFO, WARN or ERROR. Default INFO.
---

# Cerbos

Cerbos is a policy decision point for the apps you write. Keep the rules for who may view, edit or delete what in plain YAML files, and your code asks Cerbos over HTTP or gRPC instead of hard-coding permission checks. Change a policy file and every app follows at once.

## Features

- Roles, attributes and conditions written as YAML policies
- HTTP and gRPC APIs with SDKs for Go, Java, JavaScript, Python, .NET, PHP, Ruby and Rust
- Reloads policies as soon as you change the files
- Built-in API explorer to try requests in the browser
- Policy tests and an audit log of decisions

## How to use

1. Put your policy files in /DATA/AppData/cerbos/policies.
2. Open Cerbos from the your dashboard to try requests in the API explorer.
3. Point your app's Cerbos SDK at http://[ZIMAOS-IP-ADDRESS]:7599 or gRPC on port 7618.

## Before you install

Cerbos starts with no policies and denies everything until you add some. Put your policy files in `/DATA/AppData/cerbos/policies`; Cerbos reloads them when they change. Its API has no login, so keep the ports on your own network.
