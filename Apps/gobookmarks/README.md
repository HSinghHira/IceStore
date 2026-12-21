---
source: https://github.com/arran4/gobookmarks
keywords: [bookmarks, start page, links, homepage]
screenshots: [Start page, Edit mode, Edit as text, History]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: EXTERNAL_URL
    group: Web
    default: "http://localhost:8080"
    description: >-
      The address people use, like http://[ZIMAOS-IP-
      ADDRESS]:7241. Needed for GitHub and GitLab sign-in.
  - name: GBM_TITLE
    group: Look
    default: "gobookmarks"
    description: >-
      Title shown on the page.
  - name: GBM_CSS_COLUMNS
    group: Look
    default: ""
    description: >-
      Set to true to lay columns out with CSS columns.
  - name: GBM_NO_FOOTER
    group: Look
    default: "false"
    description: >-
      Set to true to hide the footer.
  - name: GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client ID.
  - name: GITHUB_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app secret.
  - name: GITHUB_SERVER
    group: Sign-in
    default: ""
    description: >-
      Your GitHub Enterprise address, if any.
  - name: GITLAB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitLab OAuth app client ID.
  - name: GITLAB_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitLab OAuth app secret.
  - name: GITLAB_SERVER
    group: Sign-in
    default: ""
    description: >-
      Your own GitLab address, if any.
  - name: DB_CONNECTION_PROVIDER
    group: Database
    default: ""
    description: >-
      Turn on database accounts, like sqlite3 or mysql.
  - name: DB_CONNECTION_STRING
    group: Database
    default: ""
    description: >-
      Database connection, like
      /var/lib/gobookmarks/gobookmarks.db.
  - name: GBM_NAMESPACE
    group: Advanced
    default: ""
    description: >-
      Name added to the repository name, to keep several
      setups apart.
  - name: SESSION_NAME
    group: Advanced
    default: "gobookmarks"
    description: >-
      Name of the sign-in cookie.
---

# gobookmarks

gobookmarks is a simple start page for your bookmarks. Your links live in one plain text file, grouped into tabs, pages, columns and categories, and every change is saved as a commit, so you can see and undo history. Keep the file in a Git repository on this server, or in your GitHub or GitLab account. Keyboard shortcuts and a search box help you open links fast.

## Features

- Bookmarks in one plain text file
- Tabs, pages, columns and categories
- Every change saved with history
- Edit by drag and drop or as text
- Search and keyboard shortcuts
- Store on this server, GitHub or GitLab

## How to use

1. Open the app and choose Login with git.
2. Make an account with a user name and password.
3. Click Edit to add your links, or edit the text file directly.

## Before you install


