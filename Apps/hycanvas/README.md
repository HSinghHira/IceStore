---
site: https://hycanvas.com
source: https://github.com/hyscaler/HyCanvas
screenshots: [Design editor, Templates, Presentation, Whiteboard]
keywords: [design, graphics, presentations, whiteboard, templates, Canva, Figma, Miro]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: AUTH_PASSWORD_SIGNUP_ENABLED
    group: Accounts
    default: "true"
    description: >-
      false stops new sign-ups with a password.
  - name: APP_URL
    group: Web
    default: "http://localhost:7426"
    description: >-
      The public address of HyCanvas, used in email links. An https
      address also turns on Secure cookies.
  - name: OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      Your OIDC provider (https). Set OIDC_CLIENT_ID and
      OIDC_CLIENT_SECRET too.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, for account emails. Set SMTP_PORT, SMTP_USERNAME,
      SMTP_PASSWORD and SMTP_FROM too.
  - name: AI_SECRET
    group: Security
    default: ""
    description: >-
      The key for secrets at rest. Blank uses the JWT secret.
---

# HyCanvas

HyCanvas is an open source alternative to Canva. Design social posts, posters, presentations, documents and whiteboards in the browser, start from templates, keep brand kits and work together in real time.

## Features

- Drag-and-drop design editor
- Presentations with slide layouts
- Whiteboards with sticky notes
- Hundreds of templates and built-in fonts
- Brand kits for colours, fonts and logos
- Workspaces with members and live editing
- Import from PowerPoint
- Optional AI tools with your own keys

## How to use

1. Open HyCanvas and create your account.
2. Pick a template or start a blank design.
3. Invite others to your workspace.

## Before you install

Create your account after the install; anyone who can open the page can sign up until you set AUTH_PASSWORD_SIGNUP_ENABLED to false. HyCanvas and PostgreSQL run in one container; the secrets are made for each install.
