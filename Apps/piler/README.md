---
site: https://www.mailpiler.org/
source: https://github.com/jsuto/piler
keywords: [email archive, archiving, compliance, retention, legal hold, smtp, search, MailStore]
services:
  - { name: Web UI, path: /, icon: globe }
variables:
  - name: ADMIN_PASSWORD
    group: Login
    default: ""
    description: >-
      Password of admin@local. Empty uses the one made on the first start
      (shown in the CREDENTIALS box). It is set again on every start.
  - name: PILER_HOSTNAME
    group: Server
    default: ""
    description: >-
      The archive's name, also used as the mail domain of piler's own emails.
      Empty uses the host of PUBLIC_URL.
---

# Piler

Piler (mailpiler) is an open-source email archive. Your mail server sends it a copy of every message over SMTP, and piler keeps them compressed, encrypted and deduplicated, with full-text search, retention rules and legal hold. MariaDB, Manticore Search and memcached run inside this one container.

## Features

- Built-in SMTP server that receives a copy of every email
- Archival and retention rules, and legal hold
- Deduplication, compression and encryption of messages and attachments
- Digital fingerprints to prove nothing was changed
- Fast full-text search, saved searches and tags
- View, export and restore emails; import EML, Maildir and mbox
- LDAP, Active Directory, IMAP and single sign-on logins
- Audit logs and 2-factor sign-in

## How to use

1. Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7671` with your ZimaOS IP before you install.
2. Open Piler and sign in as `admin@local` with the password from the CREDENTIALS box in the app logs.
3. Tell your mail server to send a copy (journal or BCC) of every email to your ZimaOS IP on port 7672.
4. Search your archive from the web page.

## Before you install

**PUBLIC_URL is required**: piler sends your browser to it after sign-in, so replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP (or set your https domain when it is behind a reverse proxy). The admin@local password is made on the first start, shown in the CREDENTIALS box in the app logs and set again on every start; change it with `ADMIN_PASSWORD` in the app settings, not on the web page. The built-in `auditor@local` account keeps upstream's default password `auditor`, so change it under Administration, Users. SMTP on port 7672 accepts mail from anyone who can reach it; keep it inside your network or limit it in piler's `smtp.acl`. Back up the whole app folder: `etc/piler.key` is needed to read the archive.
