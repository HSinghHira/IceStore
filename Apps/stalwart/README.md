---
site: https://stalw.art/
source: https://github.com/stalwartlabs/stalwart
screenshots: [Dashboard, Dashboard, dark theme, Security, Storage]
keywords: [mail server, email, imap, smtp, jmap, caldav, carddav, spam filter, Gmail, Exchange]
variables:
  - name: STALWART_RECOVERY_ADMIN
    group: Admin
    default: ""
    description: >-
      Set admin:yourpassword to sign in with a password you choose instead of the
      one printed in the log.
---

# Stalwart Mail Server

Stalwart is a complete mail server in one program. It sends and receives mail (SMTP), lets mail apps read it (IMAP, POP3 and the newer JMAP), keeps calendars and contacts (CalDAV, CardDAV) and files (WebDAV), and filters spam. Everything is set up from its web admin page.

## Features

- SMTP, IMAP, POP3 and JMAP
- Calendars, contacts and file storage
- Built-in spam and phishing filter
- DKIM, SPF, DMARC and MTA-STS
- Web admin page

## How to use

1. Right after installing, open the app's log and copy the temporary admin password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8355/admin and sign in as admin with it.
3. Follow the setup steps to add your domain and first mailbox.
4. Add the DNS records the admin page lists at your domain registrar.

## Before you install

Open the app's log right after installing. It shows a temporary admin password once. Then open http://[ZIMAOS-IP-ADDRESS]:8355/admin and sign in as admin. To get mail from the internet you need your own domain, and your router must send port 25 to port 8356 on this box. Many home internet providers block port 25.

## Ports

| Inside | On the box | What |
|---|---|---|
| 8080 | 8355 | Admin and setup page (http) |
| 25 | 8356 | SMTP from other mail servers |
| 465 | 8357 | SMTP submission over TLS |
| 587 | 8358 | SMTP submission with STARTTLS |
| 993 | 8359 | IMAP over TLS |
| 143 | 8360 | IMAP with STARTTLS |
| 4190 | 8361 | ManageSieve |
| 443 | 8362 | HTTPS (JMAP, CalDAV, CardDAV, WebDAV) |

Other mail servers only send to port 25, so forward port 25 on your router to 8356 on this box.
