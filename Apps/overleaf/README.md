---
site: https://www.overleaf.com
source: https://github.com/overleaf/overleaf
keywords: [latex, writing, academic, papers, collaborative editing]
screenshots: [Editor with PDF preview]
services:
  - { name: Overleaf, path: /, icon: globe }
  - { name: First admin setup, path: /launchpad, icon: server }
variables:
  - name: TEXLIVE_PACKAGES
    group: TeX Live
    default: ""
    description: >-
      TeX Live packages or collections to install on start, separated by
      spaces, like scheme-full or collection-latexextra biblatex. Only the
      basic scheme comes with the image. scheme-full is several GB and takes
      a long time; watch the [texlive] lines in the app log.
  - name: TEXLIVE_MIRROR
    group: TeX Live
    default: ""
    description: >-
      The CTAN mirror tlmgr downloads from, like
      https://mirror.ctan.org/systems/texlive/tlnet. Empty uses the image's
      own setting.
  - name: COMPILE_TIMEOUT
    group: TeX Live
    default: "180"
    description: >-
      How many seconds one PDF compile may take before it is stopped.
  - name: OVERLEAF_NAV_TITLE
    group: Branding
    default: ""
    description: >-
      The title in the top bar. Empty uses OVERLEAF_APP_NAME.
  - name: OVERLEAF_HEADER_IMAGE_URL
    group: Branding
    default: ""
    description: >-
      Address of a logo picture for the top bar, in place of the title.
  - name: OVERLEAF_HEADER_IMAGE_URL_LIGHT
    group: Branding
    default: ""
    description: >-
      Logo picture for the light theme. Empty uses OVERLEAF_HEADER_IMAGE_URL.
  - name: OVERLEAF_HEADER_IMAGE_URL_DARK
    group: Branding
    default: ""
    description: >-
      Logo picture for the dark theme. Empty uses OVERLEAF_HEADER_IMAGE_URL.
  - name: OVERLEAF_LEFT_FOOTER
    group: Branding
    default: ""
    description: >-
      Links in the left footer, as JSON, like
      [{"text": "Help", "url": "mailto:help@example.com"}].
  - name: OVERLEAF_RIGHT_FOOTER
    group: Branding
    default: ""
    description: >-
      Links in the right footer, as JSON, in the same form as
      OVERLEAF_LEFT_FOOTER.
  - name: OVERLEAF_SITE_LANGUAGE
    group: Branding
    default: "en"
    description: >-
      The language of the interface, like de, fr or es.
  - name: OVERLEAF_ADMIN_EMAIL
    group: Branding
    default: ""
    description: >-
      The support email shown to people when something goes wrong.
  - name: OVERLEAF_LOGIN_SUPPORT_TITLE
    group: Branding
    default: ""
    description: >-
      A heading under the sign-in form, like "Need an account?".
  - name: OVERLEAF_LOGIN_SUPPORT_TEXT
    group: Branding
    default: ""
    description: >-
      Text under that heading, like "Ask your admin to add you."
  - name: EMAIL_CONFIRMATION_DISABLED
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false to ask people to confirm their email address. Needs
      working email.
  - name: OVERLEAF_RESTRICT_INVITES_TO_EXISTING_ACCOUNTS
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so project invites can only be accepted by people who
      already have an account.
  - name: OVERLEAF_ALLOW_ANONYMOUS_READ_AND_WRITE_SHARING
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true to let anyone with a project's edit link change it
      without signing in.
  - name: OVERLEAF_PASSWORD_VALIDATION_MIN_LENGTH
    group: Sign-up and accounts
    default: "8"
    description: >-
      The shortest password people may choose.
  - name: OVERLEAF_PASSWORD_VALIDATION_MAX_LENGTH
    group: Sign-up and accounts
    default: "72"
    description: >-
      The longest password people may choose.
  - name: OVERLEAF_PASSWORD_VALIDATION_PATTERN
    group: Sign-up and accounts
    default: ""
    description: >-
      Letters a password must contain, like aA1$ for at least one
      lowercase letter, capital letter, digit and symbol.
  - name: OVERLEAF_COOKIE_SESSION_LENGTH
    group: Sign-up and accounts
    default: "432000000"
    description: >-
      How long people stay signed in, in milliseconds. The default is 5 days.
  - name: OVERLEAF_EMAIL_FROM_ADDRESS
    group: Email (SMTP)
    default: ""
    description: >-
      The sender address for invites and password resets. Overleaf only
      sends email when this and an SMTP host (or Amazon SES) are set.
  - name: OVERLEAF_EMAIL_REPLY_TO
    group: Email (SMTP)
    default: ""
    description: >-
      The address replies to Overleaf's emails go to.
  - name: OVERLEAF_EMAIL_SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.example.com.
  - name: OVERLEAF_EMAIL_SMTP_PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      Your mail server's port.
  - name: OVERLEAF_EMAIL_SMTP_SECURE
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true for port 465 (TLS from the start). Leave false for 587.
  - name: OVERLEAF_EMAIL_SMTP_USER
    group: Email (SMTP)
    default: ""
    description: >-
      The user name for your mail server.
  - name: OVERLEAF_EMAIL_SMTP_PASS
    group: Email (SMTP)
    default: ""
    description: >-
      The password for your mail server.
  - name: OVERLEAF_EMAIL_SMTP_NAME
    group: Email (SMTP)
    default: ""
    description: >-
      The host name Overleaf gives the mail server when it says hello.
  - name: OVERLEAF_EMAIL_SMTP_TLS_REJECT_UNAUTH
    group: Email (SMTP)
    default: "true"
    description: >-
      Set to false to accept a mail server with a self-signed certificate.
  - name: OVERLEAF_EMAIL_SMTP_IGNORE_TLS
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true to send without STARTTLS.
  - name: OVERLEAF_EMAIL_SMTP_LOGGER
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true to write every SMTP conversation to the log, to find
      email problems.
  - name: OVERLEAF_EMAIL_AWS_SES_ACCESS_KEY_ID
    group: Email (Amazon SES)
    default: ""
    description: >-
      Send email with Amazon SES instead of SMTP: the access key id.
  - name: OVERLEAF_EMAIL_AWS_SES_SECRET_KEY
    group: Email (Amazon SES)
    default: ""
    description: >-
      The Amazon SES secret key.
  - name: OVERLEAF_EMAIL_AWS_SES_REGION
    group: Email (Amazon SES)
    default: ""
    description: >-
      The Amazon SES region, like eu-west-1.
  - name: OVERLEAF_CUSTOM_EMAIL_FOOTER
    group: Email (SMTP)
    default: ""
    description: >-
      A line added to the end of every email, like "This server is run by
      our lab."
  - name: ENABLE_CONVERSIONS
    group: Features
    default: "true"
    description: >-
      Make previews of uploaded PDFs and images. Set to false to turn it off.
  - name: ENABLED_LINKED_FILE_TYPES
    group: Features
    default: "project_file,project_output_file"
    description: >-
      Which kinds of linked files people can add. Add url to allow files
      linked from a web address.
  - name: ENABLE_CRON_RESOURCE_DELETION
    group: Features
    default: "false"
    description: >-
      Set to true to delete projects and users for good 90 days after they
      were deleted.
  - name: OVERLEAF_MAINTENANCE_MESSAGE
    group: Features
    default: ""
    description: >-
      A message shown at the top of every page, like a planned downtime.
  - name: OVERLEAF_SECURE_COOKIE
    group: Server
    default: ""
    description: >-
      Set to true to send the sign-in cookie over https only. It is turned
      on by itself when PUBLIC_URL starts with https. Leave it out when you
      use plain http, or nobody can sign in.
  - name: OVERLEAF_BEHIND_PROXY
    group: Server
    default: ""
    description: >-
      Set to true when Overleaf is behind a reverse proxy. It is turned on
      by itself when PUBLIC_URL starts with https.
  - name: OVERLEAF_TRUSTED_PROXY_IPS
    group: Server
    default: "loopback"
    description: >-
      Addresses of reverse proxies whose X-Forwarded headers are trusted,
      separated by commas. Keep loopback in the list.
  - name: OVERLEAF_INVITE_TOKEN_SECRET
    group: Server
    default: ""
    description: >-
      Signs project invite links. It is made on first start and kept in
      icestore/secrets.env in the data folder; set it only to move an
      existing server here, and never change it afterwards.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much Overleaf writes to its logs in /var/log/overleaf: debug,
      info, warn or error.
---

# Overleaf

Overleaf Community Edition is the self-hosted version of the online LaTeX editor. Write papers, theses and reports in the browser, see the PDF next to your source and work on the same project with other people at the same time. MongoDB and Redis are built in, in one container.

## Features

- LaTeX editor with a live PDF preview and syntax highlighting
- Real-time editing with other people, with comments and chat
- Full project history to see and restore older versions
- Upload images, BibTeX files and whole projects as a zip
- Rich text mode and a visual table editor
- Admin page to add and manage users

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7262/launchpad` and make the first admin account.
2. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7262` and make a new project.
3. Add other people under Admin, Manage Users, or share a project with them.

## Before you install

Overleaf works from any device straight away. Change `localhost` in `PUBLIC_URL` to your ZimaOS IP, like `http://192.168.1.20:7262`, so links in emails and project invites point at your server. The first start takes about 3 minutes; then open `/launchpad` and make the first admin with your own email and password (the app log shows the address in the box marked CREDENTIALS). Do this soon after installing, because anyone who reaches `/launchpad` before you can make the admin.

Only TeX Live's basic scheme is in the image, so many packages are missing at first. Add `TEXLIVE_PACKAGES` in the app settings, like `scheme-full` (everything, several GB) or `collection-latexextra collection-fontsrecommended biblatex`. They are installed in the background on start and again after each update. Email, sign-up rules and branding are in the Variables tab and are added in the app settings.

This is the Community Edition: every user can run any LaTeX code on the server (there are no sandboxed compiles), so only give accounts to people you trust. The image is amd64 only, as upstream publishes no arm64 build.
