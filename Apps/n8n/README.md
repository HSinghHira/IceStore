---
site: https://n8n.io
source: https://github.com/n8n-io/n8n
screenshots: [Workflow editor, Workflows]
keywords: [automation, workflows, integrations, no-code, Zapier, Make, AI agents, webhooks]
variables:
  - name: N8N_PROTOCOL
    group: Server
    default: "http"
    description: >-
      Set to https when you open n8n through an https address.
  - name: N8N_HOST
    group: Server
    default: "localhost"
    description: >-
      The host name people use to reach n8n.
  - name: WEBHOOK_URL
    group: Server
    default: ""
    description: >-
      The public address for webhooks such as
      https://n8n.example.com/
  - name: GENERIC_TIMEZONE
    group: Server
    default: ""
    description: >-
      Time zone for schedule triggers such as Europe/Berlin.
  - name: N8N_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      error or warn or info or debug.
  - name: EXECUTIONS_DATA_PRUNE
    group: Executions
    default: "true"
    description: >-
      Delete old execution data on its own.
  - name: EXECUTIONS_DATA_MAX_AGE
    group: Executions
    default: "336"
    description: >-
      Hours to keep execution data.
---

# n8n

n8n is a visual workflow automation tool. Build a workflow by connecting steps on a canvas, and it runs on its own on a schedule, when a webhook or form is called, when a chat message arrives or when something happens in another app. It has more than 500 built-in integrations, an HTTP Request node for any other API, a Code node for JavaScript and Python, and AI agent nodes.

## Features

- Visual workflow editor with more than 500 integrations
- Triggers from schedules, webhooks, forms, chats and app events
- Code nodes for JavaScript and Python
- AI agents with your own models and tools
- Credentials kept encrypted on your server
- Execution history with each step's data

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8628 in your browser.
2. Create the owner account.
3. Click Create workflow and add a trigger.
4. Add the steps you need and turn the workflow on.

## Before you install

The first account made is the owner. Make it right after you install. For webhooks from the internet, set WEBHOOK_URL to your public address in the Variables tab. More settings are in the Variables tab; add them in the app settings.
