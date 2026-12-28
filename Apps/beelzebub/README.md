---
site: https://beelzebub.ai/
source: https://github.com/beelzebub-labs/beelzebub
keywords: [honeypot, security, intrusion detection, ssh, deception, threat intelligence, cowrie, T-Pot]
variables:
  - name: BEELZEBUB_MCP_DEPLOY_ENABLED
    group: MCP
    default: "false"
    description: >-
      Turns on the operator-only deploy tool for MCP decoys.
  - name: BEELZEBUB_MCP_DEPLOY_AUTH_TOKEN
    group: MCP
    default: ""
    description: >-
      Token for the deploy tool.
---

# Beelzebub

Beelzebub is a honeypot framework. It runs decoy services that look like real SSH, web, Telnet, MySQL and other servers, answers attackers with the responses you write in YAML (or with an AI model), and records every login try and command. This app starts four example decoys from upstream: a web server that asks for a password, an SSH shell, a Telnet shell and a MySQL banner.

## Features

- Decoy SSH, HTTP, Telnet, TCP and MCP services
- Responses defined in YAML with regular expressions
- AI-written answers from OpenAI or Ollama (set in a decoy file)
- Logs every login try, command and request
- Prometheus metrics and RabbitMQ events
- Low memory use

## How to use

1. Open the app to see the decoy web server answer 401.
2. Try ssh -p 8393 root@[ZIMAOS-IP-ADDRESS] with the password root to see the fake shell.
3. Read what was recorded in the app log or in /DATA/AppData/beelzebub/data/logs.
4. Edit or add decoys in /DATA/AppData/beelzebub/data/configurations/services and restart the app.

## Before you install

Beelzebub is a trap for attackers. Only expose its ports to the internet if you know what a honeypot is, and never reuse real passwords in its settings. A new decoy needs its port published in the app settings too.
