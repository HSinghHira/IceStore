---
site: https://farmos.org
source: https://github.com/farmOS/farmOS
screenshots: [Dashboard]
keywords: [farm, agriculture, record keeping, gardening, livestock, crops, harvest, map, homestead]
services:
  - { name: Web page, path: /, icon: globe }
---

# farmOS

farmOS is a farm management and record keeping app. Draw your fields and beds on a map, track plantings, animals, equipment and harvests, and log the work you do every day. It is built on Drupal, and PostgreSQL runs inside the app.

## Features

- Map of your land, fields, beds and buildings
- Logs for seeding, harvests, inputs, observations and activities
- Animals, plantings, equipment and other assets
- Quantities and reports from your records
- REST API and field kit for phones

## How to use

1. Open farmOS from your dashboard.
2. In the installer, pick PostgreSQL and enter the database details from the app's logs.
3. Create the admin account, then add your land and start logging.

## Before you install

farmOS opens its installer on the first visit. Pick PostgreSQL and enter database **farmos**, user **farmos**, the password from the CREDENTIALS box in the app's logs, and host **127.0.0.1** under Advanced options. Then create the admin account. PostgreSQL runs inside the app.
