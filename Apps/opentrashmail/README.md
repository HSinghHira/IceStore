---
source: https://github.com/HaschekSolutions/opentrashmail
screenshots: [Inbox]
keywords: [disposable email, temporary email, trash mail, smtp, catch-all, spam, Mailinator, Guerrilla Mail]
services:
  - { name: Web inbox, path: /, icon: mail }
variables:
  - name: DISCARD_UNKNOWN
    group: Mail server
    default: "true"
    description: >-
      Set to false to take mail for any domain, not only DOMAINS. Not for a server open to the internet.
  - name: SMTP_HOSTNAME
    group: Mail server
    default: ""
    description: >-
      The name in the mail server's greeting, like mail.example.com. Empty uses the first of DOMAINS.
  - name: ATTACHMENTS_MAX_SIZE
    group: Mail server
    default: "0"
    description: >-
      The biggest attachment kept, in bytes, like 2000000 for 2 MB. 0 means no limit.
  - name: DELETE_OLDER_THAN_DAYS
    group: Mail server
    default: "false"
    description: >-
      Delete mail older than this many days, like 30. false keeps all mail.
  - name: PASSWORD
    group: Access
    default: ""
    description: >-
      A password for the web page and the API. Empty means no password.
  - name: ALLOWED_IPS
    group: Access
    default: ""
    description: >-
      Comma-separated IP ranges allowed to use the web page and API, like 192.168.1.0/24.
  - name: TRUSTED_PROXIES
    group: Access
    default: ""
    description: >-
      Public reverse proxy ranges whose client IP headers are trusted for ALLOWED_IPS.
  - name: SHOW_ACCOUNT_LIST
    group: Access
    default: "false"
    description: >-
      Set to true so the list of every address that got mail can be seen.
  - name: ADMIN
    group: Admin
    default: ""
    description: >-
      An email address that shows the mail of every address when you open it. A catch-all view.
  - name: ADMIN_ENABLED
    group: Admin
    default: "false"
    description: >-
      Set to true to turn on the admin menu.
  - name: ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      A password for the admin menu.
  - name: WEBHOOK_URL
    group: Webhooks
    default: ""
    description: >-
      Send every mail as JSON to this address.
  - name: WEBHOOK_ALLOW_INTERNAL
    group: Webhooks
    default: "false"
    description: >-
      Set to true so webhooks set in the web page may point at addresses on your network.
  - name: DATEFORMAT
    group: Page
    default: "D.M.YYYY HH:mm"
    description: >-
      How dates are shown, in moment.js format.
  - name: NOTICE
    group: Page
    default: ""
    description: >-
      Text shown at the top of every page, like "Mail is deleted after 30 days".
---

# OpenTrashmail

OpenTrashmail is a disposable email service you run yourself. Its own SMTP server takes mail for any address on your domains, with no accounts: open an address in the web page and read what arrived, with attachments, or read it through the JSON API, an RSS feed or a webhook. Good for sign-ups, tests and keeping spam out of your real inbox.

## Features

- Built-in mail server for any address on your domains
- Web inbox with HTML mail, inline images and attachments
- JSON API, RSS feed per address and webhooks
- Random address generator
- Optional password, IP allow list and admin catch-all view
- Auto-delete of old mail

## How to use

1. Set `URL` to `http://[ZIMAOS-IP-ADDRESS]:7605` with your ZimaOS IP.
2. Open OpenTrashmail from your dashboard and click Generate random email.
3. Send mail to that address through your ZimaOS IP on port 7606, or point your domain's MX record at the box.

## Before you install

**You must set `URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7605`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7605`, or your https domain.

The mail server listens on port 7606. On your network you can test it with any mail client or `swaks --server 192.168.1.20:7606 --to test@localhost`. To get real mail from the internet, set `DOMAINS` to your domain, point the domain's MX record at your home address and forward port 25 on your router to 7606. There is no password by default: anyone who can open the page can read any address, so set `PASSWORD` or `ALLOWED_IPS` if the page is reachable from outside. More settings are in the Variables tab; add them in the app settings.
