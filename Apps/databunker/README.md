---
site: https://databunker.org/
source: https://github.com/securitybunker/databunker
screenshots: [Audit log, Profile]
keywords: [personal data, pii, gdpr, encryption, vault, tokenization, privacy, consent management]
services:
  - { name: Web page, path: /, icon: globe }
  - { name: API, path: /v1/, icon: code }
variables:
  - name: DATABUNKER_MASTERKEY
    group: Server
    default: ""
    description: >-
      The master key that encrypts the data. It is made on the first start and kept in .masterkey; only set it when you bring an existing database.
---

# Databunker

Databunker is a vault for the personal data your apps keep about people: names, emails, phone numbers, addresses. Your apps store and read records through its REST API by token, and every record is encrypted. It keeps an audit log of every access, manages consents and legal bases, and gives people a page to see, change, download or delete their own data, which helps with GDPR.

## Features

- Encrypted personal records, looked up by token, email, phone or login
- REST API and client libraries for Node.js and more
- Audit log of every access and change
- Consent and legal basis management
- Self-service page where people see, edit or delete their data
- Expiring shared records and sessions

## How to use

1. Open the app's logs and copy the ROOT TOKEN from the box marked CREDENTIALS.
2. Call the API at `http://[ZIMAOS-IP-ADDRESS]:7609/v1/` with the header `X-Bunker-Token` set to that token.
3. Open `http://[ZIMAOS-IP-ADDRESS]:7609` for the web page.

## Before you install

Nothing needs to be set. On the first start Databunker makes its encrypted SQLite database, a master key and a root API token; IceStore keeps the key and the token in the data folder (`.masterkey`, `.roottoken`) and shows the token in the app's logs, in the box marked CREDENTIALS. **Back up the whole app folder**: without the master key the data cannot be read. Databunker is meant to be called by your own apps over its API; email and SMS settings for the self-service login are in `databunker.yaml` (see upstream's docs).
