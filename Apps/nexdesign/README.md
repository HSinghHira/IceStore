---
site: https://github.com/DerKezorm/nexdesign
source: https://github.com/DerKezorm/nexdesign
screenshots: [Editor, Templates, My designs]
keywords: [design, Canva, templates, flyers, social media posts, slides, graphics, posters]
variables:
  - name: NEXDESIGN_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXDESIGN_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexdesign, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXDESIGN_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXDESIGN_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXDESIGN_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexdesign

nexdesign lets you design posts, flyers, cards, slides and moving pictures from a thousand templates on your own server. Change the text, colors and photos, then download your design as an image, PDF, PowerPoint or video.

## Features

- A thousand templates for posts, flyers, cards and slides
- Change text, colors, photos and fonts
- Moving pictures and animations
- Your own brand colors and fonts
- Download as image, PDF, PowerPoint or video
- Designs shared with other accounts

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8642 in your browser.
2. Open the nexdesign log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nexdesign made for itself on first start. More settings are in the Variables tab; add them in the app settings.
