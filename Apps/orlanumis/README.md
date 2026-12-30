---
source: https://github.com/AnaGermano6/OrlaNumis
screenshots: [Coin, Gallery, Stats]
keywords: [coins, banknotes, numismatics, collection, Numista, catalogue, collecting, inventory]
variables:
  - name: AI_AGENT
    group: AI
    default: "on"
    description: >-
      off leaves out the AI features and saves memory.
  - name: TRUSTED_PROXIES
    group: Network
    default: "none"
    description: >-
      Behind a reverse proxy: its address, like 172.18.0.1/32.
---

# Orla Numis

Orla Numis keeps a catalogue of your coin and banknote collection. Add each piece with photos and catalogue references like KM, Pick and Numista, look up details and values on Numista, group pieces into sets, and follow challenges like a full year run. Optional AI helpers can read photos for you.

## Features

- Coins and banknotes with photos
- KM, Pick and Numista references
- Numista lookups and values
- Sets and challenges
- Daily backups
- Optional AI helpers

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8773 and register. The first user is the admin.
2. Add a Numista API key in the settings if you have one.
3. Add your first coin or banknote.

## Before you install

Sign-ups close after the first user, who becomes the admin. More settings are in the Variables tab; add them in the app settings.
