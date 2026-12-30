---
site: https://github.com/DerKezorm/nexcanvas
source: https://github.com/DerKezorm/nexcanvas
screenshots: [Network plan, Floor plan, Flowchart]
keywords: [whiteboard, canvas, Freeform, Miro, Excalidraw, diagrams, flowchart, brainstorm]
variables:
  - name: NEXCANVAS_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXCANVAS_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexcanvas, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXCANVAS_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXCANVAS_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXCANVAS_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexcanvas

nexcanvas is a whiteboard for your own server, in the spirit of Apple Freeform. Put sticky notes, shapes, text, lines, pen and highlighter, photos and PDFs on an endless board, and edit it with other people at the same time.

## Features

- Sticky notes, shapes, text, pen and highlighter
- Photos and PDFs on an endless board
- Several people edit live at once
- Shape library for flowcharts, UML, floor plans and networks
- Frames and scenes to present from
- Export as PNG and PDF, and JSON Canvas

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8639 in your browser.
2. Open the nexcanvas log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nexcanvas made for itself on first start. More settings are in the Variables tab; add them in the app settings.
