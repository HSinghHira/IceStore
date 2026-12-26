---
site: https://relaticle.com/
source: https://github.com/relaticle/relaticle
screenshots: [Opportunities pipeline]
keywords: [crm, sales, pipeline, contacts, deals, customers, HubSpot, Pipedrive, Salesforce]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: REQUIRE_EMAIL_VERIFICATION
    group: Accounts
    default: "false"
    description: >-
      Set to true to make new accounts confirm their email before signing in. Needs email set up.
  - name: TRUSTED_HOSTS
    group: Server
    default: ""
    description: >-
      More comma-separated host names Relaticle should answer on, like crm.example.com behind a reverse proxy.
  - name: TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Comma-separated IPs of a reverse proxy in front of Relaticle.
  - name: SESSION_SECURE_COOKIE
    group: Server
    default: ""
    description: >-
      Set to true when you reach Relaticle over https.
  - name: CSP_MODE
    group: Server
    default: "enforce"
    description: >-
      Content security policy: enforce, report or off.
  - name: RELATICLE_UPDATE_CHECK
    group: Server
    default: "true"
    description: >-
      Set to false to stop checking for new releases.
  - name: MAIL_MAILER
    group: Email
    default: "log"
    description: >-
      How to send email: smtp, or log to only write emails to the log.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server.
  - name: MAIL_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: MAIL_ENCRYPTION
    group: Email
    default: "tls"
    description: >-
      tls, ssl or leave it out.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: "hello@example.com"
    description: >-
      The sender of emails.
  - name: MAIL_FROM_NAME
    group: Email
    default: "Relaticle"
    description: >-
      The sender's name.
  - name: OPENAI_API_KEY
    group: AI
    default: ""
    description: >-
      OpenAI API key for the assistant.
  - name: ANTHROPIC_API_KEY
    group: AI
    default: ""
    description: >-
      Anthropic API key for the assistant.
  - name: OLLAMA_BASE_URL
    group: AI
    default: ""
    description: >-
      Address of an Ollama server, like http://[ZIMAOS-IP-ADDRESS]:11434.
  - name: OLLAMA_MODEL
    group: AI
    default: ""
    description: >-
      The Ollama model to use.
  - name: SELF_HOSTED_AI_URL
    group: AI
    default: ""
    description: >-
      Address of another OpenAI-compatible AI server.
  - name: SELF_HOSTED_AI_KEY
    group: AI
    default: ""
    description: >-
      API key for that server.
  - name: SELF_HOSTED_AI_MODELS
    group: AI
    default: ""
    description: >-
      Comma-separated models on that server.
  - name: CHAT_RATE_LIMIT_PER_MINUTE
    group: AI
    default: "60"
    description: >-
      Most assistant messages per minute.
---

# Relaticle

Relaticle is a CRM for small teams. Keep companies, people, opportunities, tasks and notes in one workspace, move deals through a pipeline board, add your own fields and views, and import or export CSV files. An optional AI assistant can update records for you, and an API and MCP server connect other tools. PostgreSQL, Redis, the queue workers and live updates are inside the app.

## Features

- Companies, people, opportunities, tasks and notes
- Pipeline board, tables and saved views
- Custom fields for every record type
- CSV import and export
- Optional AI assistant with OpenAI, Anthropic or Ollama
- Several workspaces and team members, REST API and MCP

## How to use

1. Open Relaticle from your dashboard.
2. Enter your email and a password, then choose Sign up.
3. Create your workspace and add your first companies and people.

## Before you install

Relaticle needs your ZimaOS address: set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7488` with your IP, because it only answers on that address and localhost. Sign up with your email and a password on the first visit; anyone who can open the page can sign up. Emails are only written to the log until you set the email variables. PostgreSQL, Redis, the queue workers and live updates run inside the app.
