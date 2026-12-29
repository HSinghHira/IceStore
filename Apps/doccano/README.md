---
site: https://doccano.github.io/doccano/
source: https://github.com/doccano/doccano
screenshots: [Entity labeling]
keywords: [doccano, annotation, labeling, nlp, machine learning, dataset, ner]
variables:
  - name: ADMIN_USERNAME
    group: Login
    default: "admin"
    description: >-
      The admin username, used on the first start only.
  - name: ADMIN_PASSWORD
    group: Login
    default: ""
    description: >-
      The admin password, used on the first start only. Leave it out to
      use the one made on first start, shown in the CREDENTIALS box.
  - name: ADMIN_EMAIL
    group: Login
    default: "admin@example.com"
    description: >-
      The admin email address.
---

# doccano

doccano is a text annotation tool for machine learning. Label text for classification, sequence labelling (like named entities) and sequence-to-sequence tasks with a team, then export the data for training.

## Features

- Text classification
- Sequence labelling and named entities
- Sequence to sequence and image tasks
- Team projects and guidelines
- Import and export in many formats

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8228 and sign in as admin.
3. Create a project, import text and start labelling.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the admin password.
