---
site: https://gath.io/
source: https://github.com/lowercasename/gathio
screenshots: [Event page, Host view]
keywords: [events, event planning, rsvp, invitations, party, meetup, calendar, Facebook Events, Eventbrite]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: GATHIO_SITE_NAME
    group: Server
    default: "Gathio"
    description: >-
      The name shown at the top of every page.
  - name: GATHIO_EMAIL
    group: Server
    default: "contact@example.com"
    description: >-
      Your contact email, shown on the site and used as the sender.
  - name: GATHIO_CREATOR_EMAILS
    group: Server
    default: ""
    description: >-
      Comma-separated emails that may make events, like me@example.com,you@example.com. Leave it out to let anyone make events.
  - name: GATHIO_DELETE_AFTER_DAYS
    group: Server
    default: "7"
    description: >-
      Delete events this many days after they end. 0 keeps them forever.
  - name: GATHIO_SHOW_PUBLIC_EVENTS
    group: Server
    default: "false"
    description: >-
      Set to true to list events and groups marked public on the front page.
  - name: GATHIO_MAX_COMMENT_LENGTH
    group: Server
    default: "5000"
    description: >-
      Longest comment allowed, in characters.
  - name: GATHIO_FEDERATED
    group: Server
    default: "false"
    description: >-
      Set to true to let Mastodon and other fediverse users follow events. Needs an https address in PUBLIC_URL.
  - name: GATHIO_MAIL_SERVICE
    group: Email
    default: "none"
    description: >-
      How to send emails: nodemailer (SMTP), sendgrid, mailgun or none.
  - name: SMTP_SERVER
    group: Email
    default: ""
    description: >-
      SMTP server, when GATHIO_MAIL_SERVICE is nodemailer.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      SMTP port, like 587.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SENDGRID_API_KEY
    group: Email
    default: ""
    description: >-
      SendGrid API key, when GATHIO_MAIL_SERVICE is sendgrid.
  - name: MAILGUN_DOMAIN
    group: Email
    default: ""
    description: >-
      Your Mailgun sending domain, when GATHIO_MAIL_SERVICE is mailgun.
  - name: MAILGUN_API_KEY
    group: Email
    default: ""
    description: >-
      Your Mailgun sending API key.
  - name: MAILGUN_API_URL
    group: Email
    default: "https://api.mailgun.net"
    description: >-
      Mailgun's API address (https://api.eu.mailgun.net for the EU).
  - name: GATHIO_EMAIL_LOGO_URL
    group: Email
    default: ""
    description: >-
      Full address of a logo for emails. Leave it out to use Gathio's.
---

# Gathio

Gathio makes simple, private event pages. Fill in a name, a time and a place, share the link, and guests say they are coming and leave comments, with no sign-up and no tracking. Events can be grouped, and each one has a secret edit link for its host. MongoDB is inside the app.

## Features

- Event pages with a link to share, no accounts needed
- RSVPs with an optional limit on guests
- Comments and replies on each event
- Event groups for a series of events
- Secret edit link for each host, sent by email when email is set up
- Calendar files and an optional public list of events

## How to use

1. Open Gathio from your dashboard.
2. Click to make a new event, fill it in and save.
3. Keep the edit link it shows, then share the event's page.

## Before you install

Gathio needs no accounts: anyone who can open it can make an event, and each event has a secret edit link for its host. Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7480` so the links you share work on other devices. Without email set up, hosts must keep the edit link Gathio shows after saving; email settings are in the Variables tab. MongoDB runs inside the app and keeps everything in the data folder.
