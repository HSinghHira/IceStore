---
source: https://github.com/trevordotson07/HelpDesk
keywords: [helpdesk, tickets, it support, ticketing, support, Zendesk, Freshdesk]
screenshots: [Administrator overview, All tickets]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SESSION_COOKIE_SECURE
    group: Web
    default: "false"
    description: >-
      Set to true when a reverse proxy serves the app over
      https.
  - name: TRUST_PROXY_HOPS
    group: Web
    default: "1"
    description: >-
      How many proxies sit in front of the app.
  - name: TRUSTED_ORIGINS
    group: Web
    default: ""
    description: >-
      Other web addresses allowed to send sign-in requests,
      comma separated.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for notifications.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: SMTP_SECURE
    group: Email
    default: "false"
    description: >-
      Use TLS from the start (port 465).
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_FROM
    group: Email
    default: "HelpDesk <no-reply@example.org>"
    description: >-
      From address for emails.
  - name: SMTP_REPLY_TO
    group: Email
    default: ""
    description: >-
      Reply-to address for emails.
  - name: EMAIL_NOTIFY_NEW_TICKETS
    group: Email
    default: "true"
    description: >-
      Email about new tickets.
  - name: EMAIL_NOTIFY_PUBLIC_REPLIES
    group: Email
    default: "true"
    description: >-
      Email about public replies.
  - name: EMAIL_NOTIFY_RESOLVED
    group: Email
    default: "true"
    description: >-
      Email when a ticket is resolved.
  - name: EMAIL_NOTIFY_CLOSED
    group: Email
    default: "true"
    description: >-
      Email when a ticket is closed.
  - name: INBOUND_EMAIL_SECRET
    group: Email
    default: ""
    description: >-
      Secret for turning incoming emails into tickets.
  - name: ATTACHMENT_MAX_BYTES
    group: Tickets
    default: "10485760"
    description: >-
      Largest attachment, in bytes.
  - name: ATTACHMENT_ALLOWED_TYPES
    group: Tickets
    default: "*"
    description: >-
      Allowed attachment types, comma separated.
  - name: RESOLVED_AUTO_CLOSE_HOURS
    group: Tickets
    default: "24"
    description: >-
      Hours before resolved tickets close.
  - name: CANCELLED_AUTO_CLOSE_HOURS
    group: Tickets
    default: "24"
    description: >-
      Hours before cancelled tickets close.
  - name: GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google sign-in client ID.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google sign-in client secret.
  - name: MICROSOFT_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Microsoft sign-in client ID.
  - name: MICROSOFT_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Microsoft sign-in client secret.
  - name: MICROSOFT_TENANT_ID
    group: Sign-in
    default: ""
    description: >-
      Microsoft tenant ID.
  - name: MFA_ISSUER
    group: Sign-in
    default: "HelpDesk"
    description: >-
      Name shown in authenticator apps.
  - name: LDAP_URL
    group: Directory
    default: ""
    description: >-
      LDAP or Active Directory address, like
      ldap://dc.example.com.
  - name: LDAP_BIND_DN
    group: Directory
    default: ""
    description: >-
      LDAP user to sign in with.
  - name: LDAP_BIND_PASSWORD
    group: Directory
    default: ""
    description: >-
      LDAP password.
  - name: LDAP_BASE_DN
    group: Directory
    default: ""
    description: >-
      Where to look for people.
  - name: LDAP_FILTER
    group: Directory
    default: "(objectClass=person)"
    description: >-
      Which entries are people.
  - name: LDAP_SYNC_INTERVAL_MINUTES
    group: Directory
    default: "0"
    description: >-
      Minutes between directory syncs. 0 turns it off.
  - name: TEAMS_WORKFLOW_WEBHOOK_URL
    group: Microsoft Teams
    default: ""
    description: >-
      Teams workflow webhook for notifications.
  - name: TEAMS_NOTIFY_NEW_TICKETS
    group: Microsoft Teams
    default: "false"
    description: >-
      Post new tickets to Teams.
  - name: SETUP_TOKEN
    group: Advanced
    default: "(made for you)"
    description: >-
      Token to create the first administrator. Blank means one
      is made and kept.
  - name: TOTP_ENCRYPTION_KEY
    group: Advanced
    default: "(made for you)"
    description: >-
      Key for authenticator sign-in. Blank means one is made
      and kept. Never change it later.
---

# HelpDesk

HelpDesk is a self-hosted ticketing app for an organization's IT team. People send requests with custom forms, categories, priorities and attachments; support staff work them in shared queues with team routing, assignment, replies, internal notes and saved responses. It also tracks equipment requests and issued devices, service targets and reports. This IceStore version builds HelpDesk from its release source and runs PostgreSQL inside the same container. HelpDesk is a beta release.

## Features

- Request forms with categories, priorities and attachments
- Shared queues, team routing and assignment
- Replies, internal notes and saved responses
- Roles for requesters, agents and administrators
- Equipment requests, approvals and issued devices
- Service targets, schedules and reports

## How to use

1. Open the app log and copy the setup token from the CREDENTIALS box.
2. Open the app, enter the setup token and create the first administrator.
3. Add your teams, forms and people, then share the address with your users.

## Before you install


