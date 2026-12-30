---
source: https://github.com/Maxren2/ebbwell
screenshots: [Today, Calendar, Chart, Partner view]
keywords: [period tracker, cycle tracker, fertility, ovulation, menstrual, Sensiplan, Clue, Flo]
variables:
  - name: DATA_ENCRYPTION_KEY
    group: Secrets
    default: ""
    description: >-
      Made on first start and kept in the data folder. Do not
      change it afterwards, or the data can not be read.
  - name: ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The first admin password. Made on first start when empty.
  - name: LOCAL_2FA
    group: Sign-in
    default: "optional"
    description: >-
      Two-factor sign-in for local accounts: optional or required.
  - name: LOCAL_NETWORKS
    group: Sign-in
    default: ""
    description: >-
      Networks counted as local, as CIDR ranges, comma separated.
  - name: OIDC_ISSUER
    group: Single sign-on
    default: ""
    description: >-
      Your OpenID Connect provider address. Needs an https
      APP_URL.
  - name: OIDC_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      The client ID from your provider.
  - name: OIDC_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      The client secret from your provider.
  - name: BACKUP_RETENTION_DAYS
    group: Backups
    default: "14"
    description: >-
      How many days of automatic backups to keep.
  - name: SESSION_IDLE_DAYS
    group: Sign-in
    default: "14"
    description: >-
      Days of no use before you are signed out.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much it logs.
---

# Ebbwell

Ebbwell is a private, self-hosted period tracker and ovulation estimator. It learns your own cycle instead of assuming day 14, gives every prediction a range and a confidence level, and can confirm ovulation from body signs with the Sensiplan rules and LH tests. Your data is encrypted on your own server, with reminders, an app lock and partner sharing.

## Features

- Predictions for the next periods, fertile window and ovulation, with ranges
- Confirms ovulation from temperature, cervical mucus and LH tests
- Flags irregular cycles
- Data encrypted at rest with this install's own key
- Reminders, app lock, partner sharing and phone install
- Local accounts with two-factor sign-in, or single sign-on

## How to use

1. Set APP_URL to http://[ZIMAOS-IP-ADDRESS]:8690 with your ZimaOS IP address before you install.
2. Open the app log and find the CREDENTIALS box with the admin password.
3. Open http://[ZIMAOS-IP-ADDRESS]:8690 and sign in as admin.

## Before you install

Before you install, change APP_URL: put your ZimaOS IP address in place of [ZIMAOS-IP-ADDRESS]. Ebbwell makes its encryption key and the admin password on its first start. The password is in the CREDENTIALS box in the app log. Both are kept in AppData/ebbwell/data/.icestore. Without the key your data can not be read, so back the folder up. More settings are in the Variables tab; add them in the app settings.
