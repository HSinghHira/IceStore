---
site: https://docs.agent-vault.dev
source: https://github.com/Infisical/agent-vault
screenshots: [Credentials, Services, Request logs]
keywords: [ai agents, secrets, credentials, api keys, vault, proxy, mitm proxy, prompt injection, Infisical, HashiCorp Vault]
services:
  - { name: Web UI, path: /, icon: globe }
  - { name: Agent proxy, path: /, icon: server, port: 7523 }
variables:
  - name: AGENT_VAULT_MASTER_PASSWORD
    group: Server
    default: ""
    description: >-
      The master password that locks the stored credentials. It is made on
      the first start and kept in the data folder as .master_password. Do not
      change it afterwards, or the vault can't be opened.
  - name: AGENT_VAULT_ADDR
    group: Server
    default: ""
    description: >-
      The address people and agents use, like http://192.168.1.20:7522 or
      https://vault.example.com. Used in invite links and the proxy certificate.
  - name: AGENT_VAULT_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Reverse proxy addresses (CIDRs, comma separated) whose X-Forwarded-For header is trusted.
  - name: AGENT_VAULT_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      Set to debug to log one line per proxied request (never the credential values).
  - name: AGENT_VAULT_TELEMETRY
    group: Server
    default: "true"
    description: >-
      Set to false to turn off anonymous usage data.
  - name: AGENT_VAULT_ALLOW_PRIVATE_RANGES
    group: Proxy
    default: "false"
    description: >-
      Set to true so agents may reach addresses on your home network through the proxy.
  - name: AGENT_VAULT_NETWORK_ALLOWLIST
    group: Proxy
    default: ""
    description: >-
      Private addresses the proxy may reach anyway, comma separated, like 192.168.1.10,10.0.0.0/8.
  - name: AGENT_VAULT_MAX_REQUEST_BYTES
    group: Proxy
    default: "1073741824"
    description: >-
      Largest request body the proxy forwards, in bytes.
  - name: AGENT_VAULT_MAX_RESPONSE_BYTES
    group: Proxy
    default: "0"
    description: >-
      Largest response body the proxy sends back, in bytes. 0 means no limit.
  - name: AGENT_VAULT_RATELIMIT_PROFILE
    group: Proxy
    default: "default"
    description: >-
      Rate limits: default, strict, loose or off.
  - name: AGENT_VAULT_LOGS_MAX_AGE_HOURS
    group: Request logs
    default: "168"
    description: >-
      How many hours request logs are kept.
  - name: AGENT_VAULT_LOGS_MAX_ROWS_PER_VAULT
    group: Request logs
    default: "10000"
    description: >-
      Most request log rows kept for each vault. 0 means no limit.
  - name: AGENT_VAULT_SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server for invites. Leave it out to turn email off.
  - name: AGENT_VAULT_SMTP_PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      Mail server port: 587 for STARTTLS, 465 for TLS.
  - name: AGENT_VAULT_SMTP_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server user name.
  - name: AGENT_VAULT_SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server password.
  - name: AGENT_VAULT_SMTP_FROM
    group: Email (SMTP)
    default: ""
    description: >-
      Sender address, like vault@example.com. Needed when email is on.
  - name: AGENT_VAULT_SMTP_FROM_NAME
    group: Email (SMTP)
    default: "Agent Vault"
    description: >-
      Sender name shown in emails.
  - name: AGENT_VAULT_SMTP_TLS_MODE
    group: Email (SMTP)
    default: "opportunistic"
    description: >-
      TLS on port 587: opportunistic, required or none.
  - name: INFISICAL_URL
    group: Infisical credential store
    default: ""
    description: >-
      Address of an Infisical server, to keep credentials there instead of in Agent Vault.
  - name: INFISICAL_UNIVERSAL_AUTH_CLIENT_ID
    group: Infisical credential store
    default: ""
    description: >-
      Infisical machine identity client ID (Universal Auth).
  - name: INFISICAL_UNIVERSAL_AUTH_CLIENT_SECRET
    group: Infisical credential store
    default: ""
    description: >-
      Infisical machine identity client secret (Universal Auth).
---

# Agent Vault

Agent Vault stores your API keys and tokens and lets AI agents use them without ever seeing them. Agents send their requests through Agent Vault's proxy with a dummy value, and Agent Vault swaps in the real key on the way out. Upstream now recommends Infisical's hosted Agent Vault for new setups; this is the original open-source server.

## Features

- Encrypted store for API keys, tokens and passwords, grouped in vaults
- HTTPS proxy that puts the real key into each request
- Service rules: which hosts and paths each agent may reach
- Agents with their own tokens, users with roles, and request logs
- Works with Claude Code, Codex, OpenCode, Hermes and other agents

## How to use

1. Open Agent Vault and create the first account. It becomes the owner.
2. Create a vault, add your credentials and add a service for each API.
3. Create an agent, copy its token and point the agent at the proxy on port 7523.

## Before you install

The web page is at `http://[ZIMAOS-IP-ADDRESS]:7522` and the proxy agents use is at `http://[ZIMAOS-IP-ADDRESS]:7523`. The first account you create becomes the owner. A master password that locks the stored credentials is made on the first start and kept in the data folder as `.master_password`; back up the whole folder. On the agent side, install the `agent-vault` CLI and set `AGENT_VAULT_ADDR`, `AGENT_VAULT_TOKEN` and `AGENT_VAULT_VAULT` (see the upstream docs). Keep it inside your network. More settings are in the Variables tab and are added in the app settings.
