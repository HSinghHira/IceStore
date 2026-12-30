---
source: https://github.com/lazztech/Libre-Closet
screenshots: [Wardrobe, Outfits, Calendar, Edit outfit]
keywords: [wardrobe, clothes, outfits, closet, fashion, catalog, Stylebook, Cladwell]
variables:
  - name: DISABLE_REGISTRATION
    group: Accounts
    default: "false"
    description: >-
      Set true to stop new sign-ups.
  - name: APP_NAME
    group: Look
    default: "Libre Closet"
    description: >-
      The name shown in the app.
  - name: SUPPORTER_PROMPT_ENABLED
    group: Look
    default: "true"
    description: >-
      Set false to hide the support the project message.
  - name: EMAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Sender address for password reset emails.
  - name: EMAIL_TRANSPORT
    group: Email
    default: "gmail"
    description: >-
      gmail or mailgun.
  - name: EMAIL_API_KEY
    group: Email
    default: ""
    description: >-
      The Mailgun API key.
---

# Libre Closet

Libre Closet is a wardrobe organizer for your home server. Add each piece of clothing with a photo, sort it by type, colour and season, build outfits from what you own, and see the weather to pick what to wear. It works on your phone as an app and has accounts for everyone in the house.

## Features

- Clothing catalog with photos
- Outfit builder
- Types, colours and seasons
- Weather forecast
- Phone app that works offline
- Accounts for each person

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8747.
2. Sign up for an account.
3. Add your first clothes with a photo.

## Before you install

Anyone who can reach the page can sign up. Set DISABLE_REGISTRATION to true in the app settings once everyone has an account. More settings are in the Variables tab; add them in the app settings.
