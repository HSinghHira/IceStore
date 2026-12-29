---
source: https://github.com/DumbWareio/DumbPad
keywords: [notepad, notes, markdown, collaborative editing, scratchpad, Etherpad, Google Keep]
variables:
  - name: SITE_TITLE
    group: Server
    default: "DumbPad"
    description: >-
      The name shown at the top of the page.
  - name: BASE_URL
    group: Server
    default: "http://localhost:3000"
    description: >-
      The address people use to open DumbPad. Set it to an https
      address when it is behind a reverse proxy so the PIN cookie
      is marked secure.
  - name: ALLOWED_ORIGINS
    group: Server
    default: "*"
    description: >-
      Web addresses allowed to call DumbPad
  - name: LOCKOUT_TIME
    group: PIN
    default: "15"
    description: >-
      Minutes someone is locked out after too many wrong PINs.
  - name: MAX_ATTEMPTS
    group: PIN
    default: "5"
    description: >-
      Wrong PINs allowed before the lockout.
  - name: COOKIE_MAX_AGE
    group: PIN
    default: "24"
    description: >-
      Hours a browser stays signed in after the right PIN.
  - name: TRUST_PROXY
    group: Server
    default: "false"
    description: >-
      Set to true behind a reverse proxy so the real visitor
      address is used for lockouts.
  - name: HIGHLIGHT_LANGUAGES
    group: Features
    default: ""
    description: >-
      Code languages to highlight
---

# DumbPad

DumbPad is a plain, fast notepad in your browser. Notes save as you type, several people can edit the same note at once, and Markdown shows as a preview next to the text. A PIN can keep it private.

## Features

- Notes save as you type
- Live editing together, with everyone's cursor shown
- Markdown preview with code highlighting
- Many notepads, with search across all of them
- Optional PIN lock, dark mode and print

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8555 in your browser.
2. Start typing. The note saves by itself.
3. Click the plus button to make another notepad.
4. Set DUMBPAD_PIN in the app settings if you want a PIN.

## Before you install

Anyone on your network can open DumbPad until you set a PIN. To set one, type 4 to 10 digits in DUMBPAD_PIN. More settings are in the Variables tab; add them in the app settings.
