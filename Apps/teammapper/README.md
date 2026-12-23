---
site: https://teammapper.org
source: https://github.com/b310-digital/teammapper
screenshots: [Mind map]
keywords: [mind map, brainstorming, collaboration, whiteboard, Miro, MindMeister, XMind]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: FEATURE_PICTOGRAMS
    group: Features
    default: "true"
    description: >-
      Pictograms from ARASAAC.
  - name: FEATURE_ARROWS
    group: Features
    default: "false"
    description: >-
      Arrows that connect two nodes.
  - name: FEATURE_SHARING
    group: Features
    default: "true"
    description: >-
      The share button and dialog.
  - name: PICTOGRAMS_VIA_SERVER
    group: Features
    default: "false"
    description: >-
      true sends pictogram requests through the server instead of the
      browser.
  - name: AI_ENABLED
    group: AI
    default: "false"
    description: >-
      Turns on AI generate.
  - name: AI_LLM_PROVIDER
    group: AI
    default: "openai"
    description: >-
      The AI provider.
  - name: AI_LLM_URL
    group: AI
    default: ""
    description: >-
      Address of an OpenAI-compatible API.
  - name: AI_LLM_TOKEN
    group: AI
    default: ""
    description: >-
      API key for the AI provider.
  - name: AI_LLM_MODEL
    group: AI
    default: ""
    description: >-
      The model AI generate uses.
  - name: IMPRINT_URL
    group: General
    default: ""
    description: >-
      Link for the imprint in the footer.
  - name: PRIVACY_URL
    group: General
    default: ""
    description: >-
      Link for the privacy policy in the footer.
  - name: LOG_LEVEL
    group: General
    default: "warn"
    description: >-
      error, warn, log, debug or verbose.
  - name: JWT_SECRET
    group: General
    default: ""
    description: >-
      Made on the first start; set your own only to replace it.
---

# TeamMapper

TeamMapper is a mind-mapping tool for teams. Create a map in one click and share its link: everyone with the link edits the same map at the same time and sees each other's changes live. Maps can hold colours, images, links, pictograms and arrows, and can be imported and exported as JSON, Mermaid, SVG, PDF or PNG. No sign-up is needed. PostgreSQL is built in, so it runs as one container.

## Features

- Edit mind maps together in real time
- Share a map with a link, or as a read-only view
- Colours, images, links, pictograms and arrows
- Import and export JSON, Mermaid, SVG, PDF and PNG
- No accounts; unused maps are cleaned up after a set number of days
- PostgreSQL built in

## How to use

1. Open TeamMapper and click to create a new map.
2. Add nodes with the plus button or the Tab key and type to name them.
3. Share the map's link so others can edit it with you.
4. Bookmark your maps: anyone with a map's link can open it.

## Before you install

There are **no accounts** in TeamMapper: anyone who has a map's link can open and edit it, so share links with care. Maps nobody opens for `DELETE_AFTER_DAYS` (30) days are deleted. PostgreSQL runs inside the container; the database password and JWT secret are made on the first start and kept in `/data/secrets.env`.
