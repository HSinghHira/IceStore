---
site: https://itemizedapp.com
source: https://github.com/itemizedapp/itemized
screenshots: [Inventory, Scan, Shopping list, New product]
keywords: [home inventory, pantry, expiry tracker, barcode, shopping list, Grocy, groceries]
variables:
  - name: BASE_URL
    group: Server
    default: ""
    description: >-
      Public address when Itemized is behind a reverse proxy.
  - name: TRUST_PROXY
    group: Server
    default: "false"
    description: >-
      Set to true behind a reverse proxy.
  - name: BASE_PATH
    group: Server
    default: "/"
    description: >-
      Path prefix when served under a subpath.
  - name: DEFAULT_LANGUAGE
    group: Server
    default: ""
    description: >-
      Default language. Empty follows the browser.
  - name: DISABLE_UPDATE_CHECK
    group: Server
    default: "false"
    description: >-
      Set to true to stop checking for new versions.
  - name: MEDIA_MAX_FILE_SIZE
    group: Server
    default: "5MB"
    description: >-
      Largest picture people can upload.
  - name: OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect issuer address for single sign-on.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OIDC client ID.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OIDC client secret.
  - name: OIDC_AUTO_PROVISION
    group: Sign-in
    default: "false"
    description: >-
      Make accounts for new OIDC users by themselves.
  - name: OIDC_ADMIN_GROUP
    group: Sign-in
    default: ""
    description: >-
      OIDC group whose members become admins.
  - name: LLM_PROVIDER
    group: AI
    default: ""
    description: >-
      AI provider for product lookup and classification.
  - name: LLM_MODEL
    group: AI
    default: ""
    description: >-
      Model name.
  - name: LLM_BASE_URL
    group: AI
    default: ""
    description: >-
      Address of the AI service.
  - name: LLM_API_KEY
    group: AI
    default: ""
    description: >-
      API key for the AI service.
---

# Itemized

Itemized keeps track of what is in your pantry, freezer, garage and cupboards. Scan barcodes with your phone to add or use things up, get a reminder before food expires, and let low stock fill your shopping list by itself. QR labels and an optional AI helper make sorting quick.

## Features

- Inventory by location and category, with stock counts
- Due and overdue dates with push notifications
- Barcode scanning from the phone camera, with product lookup
- Shopping list by store, filled from minimum stock
- QR label designer and printing
- Household accounts with roles, OIDC sign-in and an API

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8596 in your browser.
2. Make the administrator account on the first-run screen.
3. Add your locations, such as Kitchen and Freezer.
4. Click New Product or Scan to add your first items.

## Before you install

Phones only allow the camera scanner over HTTPS. Use a reverse proxy or Tailscale for scanning on the phone. More settings are in the Variables tab; add them in the app settings.
