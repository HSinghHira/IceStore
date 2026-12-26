---
site: https://meremedical.co/
source: https://github.com/cfu288/mere-medical
screenshots: [Timeline, Summary]
keywords: [health records, medical records, patient portal, MyChart, fhir, healthcare, timeline, lab results]
services:
  - { name: Web app, path: /, icon: globe }
variables:
  - name: EPIC_CLIENT_ID_R4
    group: Epic MyChart
    default: ""
    description: >-
      Client ID for Epic MyChart (R4, recommended).
  - name: EPIC_SANDBOX_CLIENT_ID_R4
    group: Epic MyChart
    default: ""
    description: >-
      Client ID for the Epic MyChart sandbox (R4), for testing.
  - name: EPIC_CLIENT_ID
    group: Epic MyChart
    default: ""
    description: >-
      Client ID for Epic MyChart (older DSTU2 apps).
  - name: EPIC_CLIENT_ID_DSTU2
    group: Epic MyChart
    default: ""
    description: >-
      Client ID for Epic MyChart (DSTU2).
  - name: EPIC_SANDBOX_CLIENT_ID
    group: Epic MyChart
    default: ""
    description: >-
      Client ID for the Epic sandbox (older DSTU2 apps).
  - name: EPIC_SANDBOX_CLIENT_ID_DSTU2
    group: Epic MyChart
    default: ""
    description: >-
      Client ID for the Epic sandbox (DSTU2).
  - name: CERNER_CLIENT_ID
    group: Other portals
    default: ""
    description: >-
      Client ID for Cerner (Oracle Health).
  - name: ATHENA_CLIENT_ID
    group: Other portals
    default: ""
    description: >-
      Client ID for Athena Health.
  - name: ATHENA_SANDBOX_CLIENT_ID
    group: Other portals
    default: ""
    description: >-
      Client ID for the Athena Health sandbox.
  - name: VERADIGM_CLIENT_ID
    group: Other portals
    default: ""
    description: >-
      Client ID for Veradigm.
  - name: VA_CLIENT_ID
    group: Other portals
    default: ""
    description: >-
      Client ID for the VA (Veterans Affairs). Only the VA sandbox works for now.
  - name: HEALOW_CLIENT_ID
    group: Other portals
    default: ""
    description: >-
      Client ID for Healow (eClinicalWorks).
  - name: HEALOW_CLIENT_SECRET
    group: Other portals
    default: ""
    description: >-
      Client secret for Healow. When you set it, also set APP_KEY or ALLOW_PUBLIC_CONFIDENTIAL_CLIENTS.
  - name: NEXTGEN_CLIENT_ID
    group: Other portals
    default: ""
    description: >-
      Client ID for NextGen Enterprise.
  - name: NEXTGEN_CLIENT_SECRET
    group: Other portals
    default: ""
    description: >-
      Client secret for NextGen Enterprise, needed with its client ID. Also set APP_KEY or ALLOW_PUBLIC_CONFIDENTIAL_CLIENTS.
  - name: ONPATIENT_CLIENT_ID
    group: Other portals
    default: ""
    description: >-
      Client ID for OnPatient (DrChrono).
  - name: ONPATIENT_CLIENT_SECRET
    group: Other portals
    default: ""
    description: >-
      Client secret for OnPatient. Also set APP_KEY or ALLOW_PUBLIC_CONFIDENTIAL_CLIENTS.
  - name: APP_KEY
    group: Invite links
    default: ""
    description: >-
      Private key that signs invite links for portals with a client secret. Exactly the 32 characters that generate-app-key prints (run it in the app's terminal). Never share it.
  - name: APP_CONTACT
    group: Invite links
    default: ""
    description: >-
      Who people should ask for an invite link, like an email address. Shown in the app when an invite is missing.
  - name: ALLOW_PUBLIC_CONFIDENTIAL_CLIENTS
    group: Invite links
    default: "false"
    description: >-
      Set to true to let anyone who opens the app use your portals with a client secret, without an invite link.
---

# Mere Medical

Mere Medical is a personal health record. It signs in to your patient portals (Epic MyChart, Cerner, Athena, Healow, NextGen, OnPatient, the VA and more), pulls in your records and shows every visit, lab result and medicine on one timeline. Your records are kept in your own browser, not on the server, and the app works offline.

## Features

- One timeline for records from many hospitals and clinics
- Lab results, medicines, allergies, visits and documents
- Summary page with your current health picture
- Records stay in your browser and work offline
- Connects to thousands of portals through FHIR

## How to use

1. Open Mere Medical from your dashboard.
2. Make a local profile in your browser.
3. Go to Connections and add a patient portal, then sign in to it.

## Before you install

Set `PUBLIC_URL` to the address you open the app at, like `http://[ZIMAOS-IP-ADDRESS]:7477`, before you connect a portal: the portal sends you back there after you sign in. Your records live in your browser's storage, so the server keeps no data and needs no folder; use the same browser each time and use the app's export to back them up. Most portals need a client ID that you register with that portal (the [Mere Medical docs](https://meremedical.co/docs/) show how). Add them in the app settings; they are in the Variables tab.
