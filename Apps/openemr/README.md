---
site: https://www.open-emr.org
source: https://github.com/openemr/openemr
keywords: [health records, EHR, EMR, medical, clinic, practice management, scheduling, billing]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: OPENEMR_SETTING_site_addr_oath
    group: Server
    default: ""
    description: >-
      The address people use, like http://192.168.1.20:7792. Needed for the patient portal and API.
  - name: OPENEMR_SETTING_rest_api
    group: API
    default: "0"
    description: >-
      Set to 1 to turn on the REST API.
  - name: OPENEMR_SETTING_portal_onsite_two_enable
    group: Portal
    default: "0"
    description: >-
      Set to 1 to turn on the patient portal.
---

# OpenEMR

OpenEMR is a full electronic health record and practice management system used by clinics around the world. Keep patient charts, schedule appointments, write prescriptions, bill and run reports, all in the browser. MariaDB runs inside the app.

## Features

- Patient charts, encounters and clinical notes
- Calendar and appointment scheduling
- Prescriptions, lab orders and results
- Billing, insurance claims and reports
- Patient portal and many languages

## How to use

1. Install the app and wait about five minutes for the first setup.
2. Open the app log and find the CREDENTIALS box with the admin password.
3. Sign in as admin and add your clinic, users and providers.

## Before you install

The admin account is made for you on the first start: the user name is `admin` and the password is in the CREDENTIALS box in the app log. The first start takes about five minutes. This app holds health records, so keep it on your home network or behind HTTPS, and back up the app folder.
