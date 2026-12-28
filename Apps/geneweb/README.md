---
site: https://geneweb.tuxfamily.org
source: https://github.com/geneweb/geneweb
keywords: [genealogy, family tree, ancestry, GEDCOM, Gramps, MyHeritage, history]
variables:
  - name: GENEWEB_DB
    group: Database
    default: "database"
    description: >-
      Name of the family tree database made and served on the first start.
  - name: GENEWEB_ADMIN
    group: Database
    default: "admin"
    description: >-
      Wizard user name made on the first start.
  - name: GENEWEB_ADMIN_PASS
    group: Database
    default: ""
    description: >-
      Wizard password made on the first start. Blank makes a random one and prints
      it in the log.
---

# GeneWeb

GeneWeb is free genealogy software that has been used by families and large projects since 1997. You add people, families, events, sources and notes in your browser, and GeneWeb draws ascendant and descendant trees, relationship calculations between any two people, timelines, statistics and calendars. It handles very large trees quickly, supports many languages, and can keep private people hidden from visitors.

## Features

- Add people, families, events, sources and notes
- Ascendant and descendant trees and charts
- Relationship and consanguinity calculator
- Fast with trees of hundreds of thousands of people
- Wizard (editor) and friend access levels
- Many languages

## How to use

1. Open the app at http://[ZIMAOS-IP-ADDRESS]:8460/database.
2. Find the wizard password in the app's log (look for ADMIN PASSWORD).
3. Sign in as the wizard (user admin) and start adding people.

## Before you install

On the first start the app makes an empty family tree named database and a random wizard (editor) password, and prints it in the log as ADMIN PASSWORD. The user name is admin. Open http://[ZIMAOS-IP-ADDRESS]:8460/database to see the tree (replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address).
