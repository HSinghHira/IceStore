---
site: https://docs.firefly-iii.org/how-to/data-importer/
source: https://github.com/firefly-iii/data-importer
keywords: [firefly iii, data importer, csv import, bank import, gocardless, spectre, personal finance]
variables:
  - name: FIREFLY_III_ACCESS_TOKEN
    group: Firefly III
    default: ""
    description: >-
      A personal access token, so you don't have to paste it each
      time.
  - name: FIREFLY_III_CLIENT_ID
    group: Firefly III
    default: ""
    description: >-
      An OAuth client ID, instead of a token.
  - name: GOCARDLESS_GET_ACCOUNT_DETAILS
    group: Banks
    default: "false"
    description: >-
      Set to true to read extra account details from GoCardless.
  - name: NORDIGEN_ID
    group: Banks
    default: ""
    description: >-
      Your GoCardless (Nordigen) secret ID.
  - name: NORDIGEN_KEY
    group: Banks
    default: ""
    description: >-
      Your GoCardless (Nordigen) secret key.
---

# Firefly III Data Importer

The Firefly III Data Importer brings your transactions into Firefly III. Upload CSV and CAMT files from your bank, or link your accounts through GoCardless or Spectre, and map the columns once.

## Features

- CSV and CAMT files from any bank
- GoCardless and Spectre bank links
- Saved mappings you can reuse
- Duplicate checks
- Works with the Firefly III app in IceStore

## How to use

1. Set FIREFLY_III_URL to your Firefly III address in the app settings.
2. In Firefly III, make a personal access token under Options, Profile, OAuth.
3. Open http://[ZIMAOS-IP-ADDRESS]:8116, paste the token and upload your bank file.

## Before you install

Before you install, set FIREFLY_III_URL to your Firefly III address, like http://192.168.1.20:6771 for the Firefly III app in IceStore. You need a personal access token from Firefly III (Options, Profile, OAuth).
