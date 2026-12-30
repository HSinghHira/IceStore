---
site: https://stl.quest
source: https://github.com/richardsolomou/stl.quest
screenshots: [Print request board]
keywords: [3D printing, print queue, requests, STL, Kanban, Bambu, Prusa, maker]
variables:
  - name: DATABASE_URL
    group: Database
    default: ""
    description: >-
      PostgreSQL connection string to use instead of the built-in
      SQLite.
  - name: ASSET_WORKER_CONCURRENCY
    group: Processing
    default: "8"
    description: >-
      How many model previews are processed at once.
  - name: ASSET_WORKER_MEMORY_MB
    group: Processing
    default: "4096"
    description: >-
      Memory limit for model processing in MB.
  - name: AUTH_OIDC_ALLOW_SIGNUP
    group: Sign-in
    default: "true"
    description: >-
      Set to false so OIDC sign-in does not make new accounts.
---

# STL Quest

STL Quest is a board for everyone who asks you for 3D prints. People upload their models and notes, you plan them onto your printers, and each print moves from queue through printing and finishing to ready, with the person told when it is done. It keeps your model files, cost estimates and history in one place.

## Features

- Request board with queue, up next, printing, finishing and ready columns
- Printers with their material, so jobs go to the right one
- Model files in a local folder, WebDAV, S3 or a cloud account
- Cost calculator and reports
- Workspaces with invites, OIDC sign-in and two-factor authentication
- Email and push messages when prints are ready

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8601 in your browser.
2. Create the first account. It becomes the super admin.
3. Turn off Allow self-signup under Super Admin, Users if only invited people should join.
4. Add your printers in Workspace Settings and your first print request.

## Before you install

Anyone who can reach the page can make an account until you turn off self-signup. Anonymous telemetry is on by default. Turn it off under Super Admin. More settings are in the Variables tab; add them in the app settings.
