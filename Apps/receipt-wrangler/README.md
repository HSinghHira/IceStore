---
site: https://receiptwrangler.io
source: https://github.com/Receipt-Wrangler/receipt-wrangler
screenshots: [Group dashboard, Receipt]
keywords: [receipts, expenses, scanning, ocr, bills, split costs, household, Expensify, Splitwise]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ENCRYPTION_KEY
    group: Secrets
    default: ""
    description: >-
      Encrypts saved email passwords and API keys. Made on the first start and kept in the data folder. Never change it afterwards, or saved passwords and keys can't be read.
  - name: SECRET_KEY
    group: Secrets
    default: ""
    description: >-
      Signs sign-in tokens. Made on the first start. Changing it signs everyone out.
---

# Receipt Wrangler

Receipt Wrangler keeps all your receipts in one place. Snap or upload a receipt, let AI or OCR read the store, total and items, and split costs between people in a group, so everyone sees who owes what. PostgreSQL and Redis run inside the app.

## Features

- Upload or photograph receipts, with images kept for each one
- Read receipts with OCR or an AI provider (OpenAI, Gemini or a local model)
- Groups to share and split costs, with who owes whom
- Categories, tags, search and filters
- Import receipts from an email inbox
- Mobile app for Android and iPhone

## How to use

1. Open Receipt Wrangler from your dashboard.
2. Sign up. The first account you make becomes the admin.
3. Add a receipt, or set up an AI provider in the system settings to read receipts for you.

## Before you install

Nothing needs to be set. Open the app and sign up: the first account becomes the admin. PostgreSQL and Redis run inside the app, and the encryption key is made on the first start and kept in the data folder, so back that folder up. Reading receipts for you needs an AI provider, which you add in the system settings.
