---
site: https://www.projectsend.org
source: https://github.com/projectsend/projectsend
screenshots: [Dashboard, Files, Client portal]
keywords: [file sharing, client portal, uploads, downloads, Dropbox, WeTransfer, documents]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_URL
    group: General
    default: ""
    description: >-
      The address people open, used in emails and links, like
      http://192.168.1.20:7446 or your domain.
  - name: ADMIN_NAME
    group: Accounts
    default: "Administrator"
    description: >-
      The name of the first administrator.
  - name: TRUSTED_PROXIES
    group: General
    default: ""
    description: >-
      Proxies whose X-Forwarded headers ProjectSend trusts, for use behind
      a reverse proxy.
  - name: MAIL_MAILER
    group: Email
    default: ""
    description: >-
      smtp sends email through your mail server. Set MAIL_HOST, MAIL_PORT,
      MAIL_USERNAME, MAIL_PASSWORD, MAIL_FROM_ADDRESS and MAIL_FROM_NAME
      too.
---

# ProjectSend

ProjectSend lets you upload files and share them with clients and groups. Each client signs in to a private portal and sees only the files meant for them. You can see who downloaded what and when.

## Features

- Upload files and share them with clients or groups
- A private portal for each client
- Folders, categories, expiry dates and public links
- Download history and an activity log
- Client sign-up requests and invitations
- Email notifications with your own branding
- Roles, an API and API tokens
- MariaDB inside; no other containers

## How to use

1. Start ProjectSend and open the app log.
2. Copy the email and password from the CREDENTIALS box and sign in.
3. Add a client, upload a file and share it with them.

## Before you install

After the first start, open the app log and find the CREDENTIALS box. It has the email and password for the first administrator.
