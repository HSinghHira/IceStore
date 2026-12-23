---
site: https://shipshipship.io
source: https://github.com/GauthierNelkinsky/ShipShipShip
screenshots: [Admin and public page, Dark mode]
keywords: [changelog, roadmap, release notes, feedback, newsletter, Canny, Beamer, Headway]
services:
  - { name: Admin, path: /admin, icon: monitor }
variables:
  - name: BASE_URL
    group: General
    default: ""
    description: >-
      Your public address, like https://changelog.example.com. Used in
      newsletter unsubscribe links.
  - name: JWT_SECRET
    group: General
    default: ""
    description: >-
      Made on the first start; set your own only to replace it.
  - name: GIN_MODE
    group: General
    default: "release"
    description: >-
      debug for more log output.
---

# ShipShipShip

ShipShipShip gives your product a public page for its changelog and roadmap. Write release notes and planned features in a rich editor with tags and images, sort them by status, let visitors vote and send feedback, and email a newsletter to subscribers when something ships. The public page uses installable themes; the admin panel lives at /admin.

## Features

- Changelog and roadmap with statuses, tags and images
- Rich editor with Markdown support
- Visitor votes and feedback
- Newsletter to subscribers over your own SMTP server
- Installable themes for the public page
- SQLite, no extra database

## How to use

1. Open /admin and sign in with the user and password from the app log.
2. Add events (features, fixes, releases) and give them a status.
3. Install a theme under Customization so the public page shows at the root address.
4. Set up SMTP under Newsletter to email subscribers.

## Before you install

Sign in at `http://[ZIMAOS-IP-ADDRESS]:7943/admin` with the **user and password from the CREDENTIALS box in the app log** (made on the first start; set `ADMIN_PASSWORD` to pick your own). The public changelog appears at the main address after you install a theme from the admin panel; until then the main address shows the admin page. Set `BASE_URL` to your public address before sending newsletters.
