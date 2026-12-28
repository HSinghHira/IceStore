---
site: https://github.com/bakito/adguardhome-sync
source: https://github.com/linuxserver/docker-adguardhome-sync
screenshots: [Sync overview and log]
keywords: [adguard home, sync, dns, ad blocking, replica, backup dns, pi-hole]
variables:
  - name: ORIGIN_URL
    group: Origin
    default: ""
    description: >-
      The main AdGuard Home address, in place of the one in the settings
      file.
  - name: ORIGIN_USERNAME
    group: Origin
    default: ""
    description: >-
      Its username.
  - name: ORIGIN_PASSWORD
    group: Origin
    default: ""
    description: >-
      Its password.
  - name: REPLICA1_URL
    group: Replicas
    default: ""
    description: >-
      An AdGuard Home to copy to. Use REPLICA1_, REPLICA2_ and so on
      instead of the replica in the settings file, and remove that one.
  - name: REPLICA1_USERNAME
    group: Replicas
    default: ""
    description: >-
      Its username.
  - name: REPLICA1_PASSWORD
    group: Replicas
    default: ""
    description: >-
      Its password.
  - name: REPLICA2_URL
    group: Replicas
    default: ""
    description: >-
      A second AdGuard Home to copy to.
  - name: REPLICA2_USERNAME
    group: Replicas
    default: ""
    description: >-
      The username of the second replica.
  - name: REPLICA2_PASSWORD
    group: Replicas
    default: ""
    description: >-
      The password of the second replica.
  - name: REPLICA1_AUTO_SETUP
    group: Replicas
    default: "false"
    description: >-
      Set to true to set up a brand-new replica on the first sync.
  - name: ORIGIN_INSECURE_SKIP_VERIFY
    group: Origin
    default: "false"
    description: >-
      Set to true when the origin uses a self-signed https certificate.
  - name: CRON
    group: Sync
    default: "*/10 * * * *"
    description: >-
      How often to sync, as a cron line. The image sets every 10 minutes.
  - name: RUN_ON_START
    group: Sync
    default: "true"
    description: >-
      Sync once as soon as the app starts.
  - name: API_USERNAME
    group: Web page
    default: ""
    description: >-
      A username for the sync page.
  - name: API_PASSWORD
    group: Web page
    default: ""
    description: >-
      A password for the sync page.
  - name: API_DARK_MODE
    group: Web page
    default: "true"
    description: >-
      Dark sync page.
  - name: CONTINUE_ON_ERROR
    group: Sync
    default: "false"
    description: >-
      Keep going with the other replicas when one fails.
  - name: FEATURES_DHCP_SERVER_CONFIG
    group: What to sync
    default: "true"
    description: >-
      Copy the DHCP server settings.
  - name: FEATURES_DHCP_STATIC_LEASES
    group: What to sync
    default: "true"
    description: >-
      Copy static DHCP leases.
  - name: FEATURES_DNS_REWRITES
    group: What to sync
    default: "true"
    description: >-
      Copy DNS rewrites.
  - name: FEATURES_FILTERS_USER_RULES
    group: What to sync
    default: "true"
    description: >-
      Copy your custom filtering rules.
  - name: FEATURES_CLIENT_SETTINGS
    group: What to sync
    default: "true"
    description: >-
      Copy client settings.
  - name: FEATURES_GENERAL_SETTINGS
    group: What to sync
    default: "true"
    description: >-
      Copy general settings.
  - name: CONFIGFILE
    group: Advanced
    default: "/config/adguardhome-sync.yaml"
    description: >-
      Where the settings file is.
---

# AdGuard Home Sync

AdGuard Home Sync copies the settings of one AdGuard Home (the origin) to one or more others (the replicas): filter lists, custom rules, DNS rewrites, clients, DHCP and more. Run two AdGuard Homes for backup and keep them the same without doing it twice. A small web page shows each sync and its log.

## Features

- Syncs filters, rules, rewrites, clients, services and DNS settings
- One origin to any number of replicas
- Runs on a schedule you choose
- Web page with the sync log

## How to use

1. Install the app. It makes a settings file on first start.
2. Open /DATA/AppData/adguardhome-sync/config/adguardhome-sync.yaml in the Files app and fill in the origin (your main AdGuard Home) and the replica (the one to copy to), with their addresses, usernames and passwords.
3. Restart the app and open it to see each sync.

## Before you install

After the first start, fill in your AdGuard Home addresses and logins in /DATA/AppData/adguardhome-sync/config/adguardhome-sync.yaml, then restart the app. Until then the sync fails, which is expected. The sync page has no password unless you set API_USERNAME and API_PASSWORD.
