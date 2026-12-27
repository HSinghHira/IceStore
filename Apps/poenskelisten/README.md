---
source: https://github.com/aunefyren/poenskelisten
screenshots: [Your wishlists, The wishes on a wishlist]
keywords: [wishlist, gift list, christmas, birthday, wedding registry, family, presents]
variables:
  - name: name
    group: Look
    default: ""
    description: >-
      The app's name at the top of the page. Default Pønskelisten.
  - name: language
    group: Look
    default: ""
    description: >-
      Language for people who haven't picked one, like en or nb. Default
      en.
  - name: smtphost
    group: Email
    default: ""
    description: >-
      Your mail server, to send reminders and password resets.
  - name: smtpport
    group: Email
    default: ""
    description: >-
      Your mail server's port.
  - name: smtpusername
    group: Email
    default: ""
    description: >-
      Your mail server login.
  - name: smtppassword
    group: Email
    default: ""
    description: >-
      Your mail server password.
  - name: smtpfrom
    group: Email
    default: ""
    description: >-
      The sender address of the emails.
  - name: disablesmtp
    group: Email
    default: ""
    description: >-
      Set to false to turn email on once the settings above are filled in.
---

# Pønskelisten

Pønskelisten is a wishlist app for birthdays, Christmas and weddings. Make wishlists, share them with groups of family and friends, and let others claim a gift so nobody buys the same thing twice, without the wishlist's owner ever seeing who claimed what.

## Features

- Wishlists with links, prices, notes and pictures
- Share lists with groups, like family or friends
- Claim a wish in secret so gifts are never bought twice
- Collaborators can help keep a wishlist up to date
- Invite codes, an admin panel, two-factor sign-in and single sign-on
- Email reminders when SMTP is set up

## How to use

1. Set externalurl to http://[ZIMAOS-IP-ADDRESS]:7620 and install.
2. Open the app's logs in ZimaOS and copy the invite code.
3. Open Pønskelisten and register with that code. The first account is the admin.
4. Make a group, invite your family and start your wishlist.

## Before you install

Set `externalurl` to `http://[ZIMAOS-IP-ADDRESS]:7620` (the address you will open Pønskelisten at, with the port) before you install: sign-in only works from that address. Registering needs an invite code: open the app's logs and look for "generated new invite code". The first account is the admin.
