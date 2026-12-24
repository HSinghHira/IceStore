---
site: https://www.chatwoot.com
source: https://github.com/chatwoot/chatwoot
screenshots: [Conversations, Conversations (dark mode)]
keywords: [customer support, live chat, helpdesk, shared inbox, omnichannel, chat widget, Intercom, Zendesk, Freshdesk]
services:
  - { name: Chatwoot, path: /, icon: globe }
  - { name: Super admin, path: /super_admin, icon: server }
variables:
  - name: ENABLE_ACCOUNT_SIGNUP
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so anyone can make a new Chatwoot account from the sign-up
      page.
  - name: MAILER_SENDER_EMAIL
    group: Email (SMTP)
    default: "Chatwoot <accounts@chatwoot.com>"
    description: >-
      The sender of emails, like Support <support@example.com>.
  - name: SMTP_ADDRESS
    group: Email (SMTP)
    default: ""
    description: >-
      Your SMTP server. Leave it out and no emails are sent.
  - name: SMTP_PORT
    group: Email (SMTP)
    default: "1025"
    description: >-
      SMTP port, like 587.
  - name: SMTP_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      SMTP user name.
  - name: SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      SMTP password.
  - name: SMTP_DOMAIN
    group: Email (SMTP)
    default: ""
    description: >-
      The domain sent in the SMTP greeting, like example.com.
  - name: SMTP_AUTHENTICATION
    group: Email (SMTP)
    default: ""
    description: >-
      plain, login or cram_md5. Leave it out for your server's default.
  - name: SMTP_ENABLE_STARTTLS_AUTO
    group: Email (SMTP)
    default: "true"
    description: >-
      Set to false if your SMTP server has no STARTTLS.
  - name: SMTP_SSL
    group: Email (SMTP)
    default: ""
    description: >-
      Set to true for SMTP over SSL (port 465).
  - name: MAILER_INBOUND_EMAIL_DOMAIN
    group: Email (SMTP)
    default: ""
    description: >-
      Domain for replies by email to conversations, when you forward mail
      to Chatwoot.
  - name: FORCE_SSL
    group: Server
    default: "false"
    description: >-
      Set to true when you open Chatwoot only over https through a reverse
      proxy.
  - name: DEFAULT_LOCALE
    group: Server
    default: "en"
    description: >-
      Language for new accounts, like en, de or fr.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much the app logs: debug, info, warn or error.
---

# Chatwoot

Chatwoot is an open-source customer support platform, an alternative to Intercom and Zendesk. Conversations from your website chat widget, email, WhatsApp, Facebook, Instagram, Telegram and more land in one shared inbox where your team answers, assigns and labels them. PostgreSQL, Redis and the Sidekiq worker run inside this one container.

## Features

- Website live-chat widget you add with one script tag
- Email, WhatsApp, Facebook, Instagram, Telegram, Line, SMS and API channels
- Assign, label and prioritise conversations; private notes and @mentions
- Canned replies, automation rules and business hours
- Help center (knowledge base) and customer satisfaction surveys
- Reports on conversations, agents, labels and teams

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7617` and make your admin account on the setup page.
2. Add an inbox (website, email, ...) under Settings, Inboxes.
3. Invite your team under Settings, Agents.

## Before you install

Change `localhost` in `PUBLIC_URL` to your ZimaOS IP (`http://[ZIMAOS-IP-ADDRESS]:7617`) or your own https address: the website widget code and email links use it, and a widget on a public website needs an address the internet can reach (a reverse proxy with your domain, then `FORCE_SSL=true`). The first start takes about five minutes. Then the first person to open the page makes the admin account, so open it right away. Without SMTP settings Chatwoot sends no emails, so invites and password resets won't arrive. Social channels (Facebook, Instagram, WhatsApp Cloud) need app keys and a public https address; see upstream's [self-hosted docs](https://www.chatwoot.com/docs/self-hosted).
