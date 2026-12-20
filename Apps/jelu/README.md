---
source: https://github.com/bayang/jelu
keywords: [books, reading tracker, reading list, library, Goodreads]
screenshots: [Home, My books, Book details]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: JELU_DATABASE_JOURNALMODE
    group: Database
    default: "delete"
    description: >-
      Set wal for faster reads when several people use Jelu. Keep delete
      if the database folder is on a network share.
  - name: JELU_SESSION_DURATION
    group: Sign-in
    default: "604800"
    description: >-
      How long you stay signed in, in seconds. The default is 7 days.
  - name: JELU_AUTH_PROXY_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      Trust a user name sent by your reverse proxy (Authelia, Authentik and
      the like).
  - name: JELU_AUTH_PROXY_HEADER
    group: Sign-in
    default: "X-Authenticated-User"
    description: >-
      The header your proxy puts the user name in.
  - name: JELU_AUTH_PROXY_ADMINNAME
    group: Sign-in
    default: ""
    description: >-
      The proxy user name that becomes the Jelu admin.
  - name: JELU_AUTH_LDAP_ENABLED
    group: LDAP
    default: "false"
    description: >-
      Sign in with an LDAP server.
  - name: JELU_AUTH_LDAP_URL
    group: LDAP
    default: ""
    description: >-
      LDAP server address, like ldap://192.168.1.10:389/dc=example,dc=com.
  - name: JELU_AUTH_LDAP_USERSEARCHFILTER
    group: LDAP
    default: ""
    description: >-
      Filter that finds a user, like (uid={0}).
  - name: JELU_AUTH_LDAP_USERSEARCHBASE
    group: LDAP
    default: ""
    description: >-
      Where to search for users, like ou=people.
  - name: JELU_AUTH_LDAP_USERDN
    group: LDAP
    default: ""
    description: >-
      The account Jelu uses to search LDAP.
  - name: JELU_AUTH_LDAP_PASSWORD
    group: LDAP
    default: ""
    description: >-
      That account's password.
  - name: JELU_FILES_RESIZEIMAGES
    group: Files
    default: "true"
    description: >-
      Shrink cover images when they are saved.
---

# Jelu

Jelu is your own Goodreads. Keep track of what you are reading, what you have read and what you want to read, write reviews and keep your reading history on your own server.

## Features

- Add books by title, author or ISBN, with details filled in for you
- Reading events, shelves, tags and a to-read list
- Reviews and quotes, and see other users' libraries
- Import from Goodreads or an ISBN list, and export to CSV
- Several users, with LDAP or reverse proxy sign-in

## How to use

1. Open Jelu right away and make the first account.
2. Add a book by searching its title or ISBN.
3. Mark when you start and finish it.

## Before you install

Jelu has no default login: the first account made at http://[ZIMAOS-IP-ADDRESS]:7015 becomes the admin, so make yours right after installing. It is a Java app and takes about a minute to start. Book lookups use the Calibre metadata tool that comes in the image. Settings that are lists (allowed CORS origins, folders users may browse, metadata providers) go in an application.yml file in the config folder; the simple ones are listed under Variables.
