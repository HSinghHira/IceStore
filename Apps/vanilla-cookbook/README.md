---
source: https://github.com/jt196/vanilla-cookbook
keywords: [recipes, recipe manager, meal planning, cooking]
screenshots: [A recipe, All recipes, Shopping list (dark theme)]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: VITE_SITE_NAME
    group: Site
    default: "Vanilla Cookbook"
    description: >-
      Name shown in the browser tab and header.
  - name: BODY_SIZE_LIMIT
    group: Site
    default: "5242880"
    description: >-
      Largest upload in bytes.
  - name: OIDC_ISSUER_URL
    group: Sign-in
    default: ""
    description: >-
      Your OIDC provider, like Authentik or Keycloak.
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
  - name: GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub sign-in client ID.
  - name: GITHUB_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub sign-in client secret.
  - name: BACKUP_CRON_SCHEDULE
    group: Backups
    default: "0 3 * * 0"
    description: >-
      When the database backup runs (cron).
---

# Vanilla Cookbook

Vanilla Cookbook keeps your recipes in one tidy place. Paste a link and it scrapes the recipe from thousands of sites, or type your own. Scale servings, convert units, follow the steps in cook mode, plan meals on a calendar and build a shopping list from the ingredients. It imports from Paprika and other apps and works as an installable app on your phone.

## Features

- Recipe scraper for thousands of sites
- Scale servings and convert units
- Meal planning calendar
- Shopping list from ingredients
- Import from Paprika and others
- Several users, light and dark themes

## How to use

1. Open the app and type the admin user details it asks for.
2. Add a recipe with the + button or paste a link.
3. Plan meals on the calendar and add ingredients to the shopping list.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in ORIGIN with your ZimaOS IP address before you install, or you cannot sign in.
