---
site: https://mijascope.pages.dev
source: https://github.com/XJOC/mijhar
screenshots: [Dashboard, Dashboard in dark mode]
keywords: [dashboards, business intelligence, SQL, Metabase, charts, MySQL, PostgreSQL, SQLite, reports]
variables:
  - name: PUBLIC_URL
    group: Network
    default: ""
    description: >-
      The address people use to open MijaScope such as
      https://bi.example.com. Needed for links in emails.
---

# MijaScope

MijaScope (also called Mijhar) is a small alternative to Metabase. Connect it to MySQL, MariaDB, PostgreSQL or SQLite, ask questions in SQL or with the visual builder, and put the answers on dashboards with filters and 15 kinds of charts. It is one 18 MB program that starts in a moment and leaves your databases unchanged.

## Features

- Questions in SQL or with a visual builder
- Dashboards with filters, drill-down and auto refresh
- 15 chart types, pivot tables and goal lines
- Email alerts, scheduled reports, public links and Excel, PDF and CSV exports
- Roles with folder, database, table and column access
- 14 languages and your own name, logo and colors

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8606 in your browser right after you install.
2. Make the admin account with your name, email and a password.
3. Click Add database and fill in its connection details.
4. Choose New, SQL query, save the question and add it to a dashboard.

## Before you install

Until the admin account exists anyone who can reach the page can make it. Make it right after you install. For a database on this ZimaOS use its IP address in place of localhost. More settings are in the Variables tab; add them in the app settings.
