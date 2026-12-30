---
source: https://github.com/jesposito/Facet
screenshots: [Public portfolio, Unlisted resume]
keywords: [portfolio, personal website, resume, CV, profile, blog, about.me, Linktree]
variables:
  - name: APP_URL
    group: Site
    default: ""
    description: >-
      The address of your site, like https://me.example.com. Used
      in links and share cards.
  - name: ADMIN_EMAILS
    group: Sign-in
    default: ""
    description: >-
      The email of the first admin account, used only on the first
      start.
  - name: ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The first admin password, used only on the first start.
      Leave empty for a random one.
---

# Facet

Facet is a personal website you host yourself. Your profile, work history, projects, writing and talks live in one place, with a different view for each audience. A recruiter sees your jobs, a conference organiser sees your talks and a client sees case studies. Everything is kept in a SQLite database and an uploads folder on your own server.

## Features

- Profile, work history, projects, posts and talks
- Views that show each audience only what fits them
- Private share links and password-protected views
- Import from a CV or LinkedIn export
- Themes, custom domain and an admin area

## How to use

1. Open the Files app and read AppData/facet/data/.admin-credentials for the first password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8668/admin and sign in as admin@example.com with that password.
3. Change the email and password under Settings, then fill in your profile.

## Before you install

Facet makes the admin account admin@example.com with a random password. The password is in the file AppData/facet/data/.admin-credentials, which you can open in the Files app. More settings are in the Variables tab; add them in the app settings.
