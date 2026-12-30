---
source: https://github.com/orohde/Wissen
screenshots: [Home, A page, Search, Editor]
keywords: [wiki, knowledge base, Markdown, notes, documentation, Obsidian, Wiki.js, BookStack]
variables:
  - name: WISSEN_ADMIN_USER
    group: Sign-in
    default: ""
    description: >-
      Makes this admin on the first start, with
      WISSEN_ADMIN_PASSWORD.
  - name: WISSEN_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The first admin's password.
  - name: WISSEN_TRUSTED_PROXIES
    group: Network
    default: ""
    description: >-
      Proxy addresses allowed to send X-Forwarded-For.
  - name: WISSEN_OIDC_ISSUER
    group: Single sign-on
    default: ""
    description: >-
      OIDC provider address, like your Pocket ID.
  - name: WISSEN_OIDC_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      OIDC client ID.
  - name: WISSEN_OIDC_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      OIDC client secret.
---

# Wissen

Wissen is a knowledge base built on plain files. Every page is a Markdown file in your folder, so you can also open and edit them with any editor or sync tool. Wissen adds a clean editor, full-text search over pages and PDFs, links between pages, version history, areas with their own permissions, and sign-in with accounts or Pocket ID.

## Features

- Pages are plain Markdown files in your folder
- Full-text search, also inside PDFs
- Editor with links between pages
- Version history
- Areas with their own permissions
- Sign-in with OpenID Connect

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8725 from your home network. The first visit makes the first admin.
2. Under Settings, Storage, make your first area.
3. Write your first page.

## Before you install

The first admin can only be made from your home network. Your pages are in /DATA/Documents/Wissen as normal files. More settings are in the Variables tab; add them in the app settings.
