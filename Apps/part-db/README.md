---
site: https://docs.part-db.de
source: https://github.com/Part-DB/Part-DB-server
keywords: [electronics, parts, inventory, components, stock]
screenshots: [Parts list, Part details, New part]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: API docs, path: /api, icon: code }
variables:
  - name: ALLOW_ATTACHMENT_DOWNLOADS
    group: Attachments
    default: "0"
    description: >-
      Set 1 to let users save files from a web address onto the server,
      like datasheets.
  - name: ATTACHMENT_DOWNLOAD_BY_DEFAULT
    group: Attachments
    default: "0"
    description: >-
      Set 1 to tick "download external file" by default.
  - name: MAX_ATTACHMENT_FILE_SIZE
    group: Attachments
    default: ""
    description: >-
      Biggest attachment, like 100M or 1G.
  - name: USE_GRAVATAR
    group: Look
    default: "0"
    description: >-
      Set 1 to show Gravatar pictures for users without their own.
  - name: BANNER
    group: Look
    default: ""
    description: >-
      Text shown on the home page.
  - name: TABLE_DEFAULT_PAGE_SIZE
    group: Look
    default: ""
    description: >-
      Rows shown per page in tables.
  - name: DEFAULT_URI
    group: Address
    default: ""
    description: >-
      The address Part-DB is reached at, like http://[ZIMAOS-IP-ADDRESS]:7019/.
      Used for links in emails and labels.
  - name: TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      Reverse proxy addresses to trust, like 172.16.0.0/12.
  - name: TRUSTED_HOSTS
    group: Address
    default: ""
    description: >-
      A pattern of the host names allowed, like ^(parts\.example\.com)$.
      Blank allows any.
  - name: REDIRECT_TO_HTTPS
    group: Address
    default: "0"
    description: >-
      Set 1 to send every visit to https. Only behind a reverse proxy with https.
  - name: MAILER_DSN
    group: Email
    default: ""
    description: >-
      Mail server, like smtp://user:pass@smtp.example.com:587.
  - name: EMAIL_SENDER_EMAIL
    group: Email
    default: ""
    description: >-
      The From address on emails.
  - name: EMAIL_SENDER_NAME
    group: Email
    default: "Part-DB Mailer"
    description: >-
      The From name on emails.
  - name: ALLOW_EMAIL_PW_RESET
    group: Email
    default: "0"
    description: >-
      Set 1 to let users reset a forgotten password by email.
  - name: FIXER_API_KEY
    group: Prices
    default: ""
    description: >-
      fixer.io key for exchange rates when your base currency is not EUR.
  - name: CHECK_FOR_UPDATES
    group: Updates
    default: "1"
    description: >-
      Set 0 to stop asking GitHub for new versions.
  - name: DISABLE_BACKUP_DOWNLOAD
    group: Updates
    default: "1"
    description: >-
      Set 0 to allow downloading backups from the web page.
  - name: SAML_ENABLED
    group: Single sign-on
    default: "0"
    description: >-
      Set 1 for SAML sign-in. The SAML_IDP_* and SAML_SP_* settings are
      described in Part-DB's configuration docs.
  - name: MCP_ENABLED
    group: AI
    default: "0"
    description: >-
      Set 1 to turn on the MCP server at /mcp for AI tools.
  - name: APP_SECRET
    group: Security
    default: ""
    description: >-
      Key that signs cookies. Leave blank: one is made on first start and
      kept in the db folder.
  - name: INITIAL_ADMIN_PW
    group: Security
    default: ""
    description: >-
      The admin password set when the database is first made. Leave blank:
      one is made and shown in the app log under CREDENTIALS.
  - name: DATABASE_URL
    group: Database
    default: "sqlite:///%kernel.project_dir%/var/db/app.db"
    description: >-
      Database address. Leave it for the built-in SQLite file, or use a
      mysql:// or postgresql:// address.
---

# Part-DB

Part-DB is an inventory for electronic parts. Record what you have, where it is stored, what it cost and where to buy more, and find any part in seconds.

## Features

- Parts with categories, footprints, makers and storage places
- Datasheets, pictures and files on every part
- Prices from several shops, in any currency
- Import from Digi-Key, Mouser, LCSC, Octopart and more
- Labels with barcodes, projects and bills of materials
- Users and groups with detailed rights, and 2FA

## How to use

1. Open the app log and find the admin password under CREDENTIALS.
2. Sign in as admin and change the password.
3. Add your storage places and categories, then your parts.

## Before you install

Set BASE_CURRENCY to your money (EUR, USD, GBP and so on) before the first start: Part-DB keeps every price in it and it can't be changed later. On first start this image makes the database by itself (upstream's DB_AUTOMIGRATE) and sets a random admin password, shown in the app log in the CREDENTIALS box; sign in at http://[ZIMAOS-IP-ADDRESS]:7019 as admin and change it. Later updates migrate the database on start too, after saving a backup in uploads/.automigration-backup. Part-DB runs over plain http, which is fine at home; put a reverse proxy with https in front before you open it to the internet. Info providers (Digi-Key, Mouser, LCSC and others) are set up in the app's system settings.
