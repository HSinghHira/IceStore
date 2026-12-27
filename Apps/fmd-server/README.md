---
site: https://fmd-foss.org/
source: https://gitlab.com/fmd-foss/fmd-server
keywords: [fmd, find my device, phone tracker, android, lost phone, location]
variables:
  - name: FMD_REGISTRATIONTOKEN
    group: Server
    default: ""
    description: >-
      When set, new devices need this token to register.
  - name: FMD_USERIDLENGTH
    group: Server
    default: "5"
    description: >-
      Length of the user ids it hands out.
  - name: FMD_MAXSAVEDLOC
    group: Server
    default: "1000"
    description: >-
      How many locations to keep per device.
---

# FMD Server

FMD Server is the server for FMD (Find My Device), the open-source Android app that helps you find a lost phone. The phone sends its location to your own server, and from the web page you can see it on a map, ring the phone, lock it or take a picture.

## Features

- See your phone's location on a map
- Ring, lock or wipe the phone
- Take a picture with the phone's camera
- Data is end-to-end encrypted
- Your own server, no Google needed

## How to use

1. Install the FMD app on your Android phone (F-Droid).
2. In the app, register with the server http://[ZIMAOS-IP-ADDRESS]:8186.
3. Open http://[ZIMAOS-IP-ADDRESS]:8186 and sign in with the same id and password.

## Before you install

Start the installation. It is ready in a second. In the FMD Android app, use http://[ZIMAOS-IP-ADDRESS]:8186 as the server. To reach it when the phone is away from home, put it behind a reverse proxy with https.
