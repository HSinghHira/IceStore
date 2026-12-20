---
source: https://github.com/cmintey/wishlist
keywords: [wish list, gifts, family, registry]
screenshots: [Family home page, Edit a wish, My wishes on a phone]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: TOKEN_TIME
    group: General
    default: "72"
    description: >-
      Hours before sign-up and password reset links expire.
  - name: DEFAULT_CURRENCY
    group: General
    default: "USD"
    description: >-
      Currency code used by default for prices.
  - name: MAX_IMAGE_SIZE
    group: General
    default: "5000000"
    description: >-
      Largest picture upload in bytes.
  - name: ENABLE_SIGNUP
    group: Sign-in
    default: ""
    description: >-
      true lets anyone sign up without an invite.
  - name: SECURITY_DISABLE_PASSWORD_LOGIN
    group: Sign-in
    default: ""
    description: >-
      true allows only OIDC sign-in.
  - name: OIDC_ENABLE
    group: Sign-in
    default: ""
    description: >-
      true turns on OpenID Connect sign-in.
  - name: OIDC_DISCOVERY_URL
    group: Sign-in
    default: ""
    description: >-
      OIDC issuer URL.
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
  - name: OIDC_PROVIDER_NAME
    group: Sign-in
    default: ""
    description: >-
      Name on the sign-in button.
  - name: OIDC_ADMIN_GROUP
    group: Sign-in
    default: ""
    description: >-
      IdP group whose members become admins.
---

# Wishlist

Wishlist is a gift registry for your family and friends. Everyone keeps their own list of things they would like, with links, prices and pictures pulled from the shop page, and others claim items to buy without the owner seeing who claimed what. Make groups for the family and for friends, share public lists, and let people sign up with an invite link.

## Features

- Personal wish lists with link, price and picture
- Claim items secretly so gifts stay a surprise
- Groups for family, friends or events
- Public lists you can share by link
- Invite links and optional OIDC sign-in
- Works well on phones

## How to use

1. Set ORIGIN before you install.
2. Open the app and make the first account in the setup wizard (it becomes the admin).
3. Invite family members and start adding wishes.

## Before you install

Set ORIGIN to the address you will open (http://your-ZimaOS-IP:7209) before you install, or sign-in and forms fail.

The first account made in the setup wizard becomes the admin, so open the page right after installing.
