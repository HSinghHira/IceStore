---
site: https://www.eventschedule.com
source: https://github.com/eventschedule/eventschedule
screenshots: [Venue schedule, Public schedule, Event page, Edit event]
keywords: [events, calendar, tickets, venues, schedule, RSVP, Eventbrite, Meetup]
variables:
  - name: APP_NAME
    group: General
    default: "Event Schedule"
    description: >-
      Name shown in the app and in emails.
  - name: APP_KEY
    group: Security
    default: ""
    description: >-
      Encryption key. Blank uses the one made on the first start and kept in the
      storage folder.
  - name: TRUSTED_PROXIES
    group: Network
    default: ""
    description: >-
      Reverse proxies to trust (use * behind one proxy with an https APP_URL).
  - name: LOG_LEVEL
    group: Logging
    default: "warning"
    description: >-
      Log level (debug, info, warning, error).
---

# Event Schedule

Event Schedule gives venues, performers, communities and curators a public calendar page for their events. Add events by hand, import them from Google Calendar, CalDAV, iCal feeds or a pasted flyer with AI, and people can follow the schedule, add events to their calendars and buy tickets with Stripe or Invoice Ninja. It also sends newsletters, takes RSVPs, shows QR check-in at the door and can be embedded on your own website.

## Features

- Public schedule pages for venues, talent and curators
- Ticket sales, RSVPs and QR check-in
- Import from Google Calendar, CalDAV and iCal feeds
- Newsletters and follower notifications
- Embeds for your own website
- Many languages and time zones

## How to use

1. Open the app and sign up. The first account is the admin.
2. Create a schedule and add your first events.
3. Share the schedule link or embed it on your website.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in APP_URL with your ZimaOS IP address before you install. Forms answer with an error when APP_URL does not match the address in your browser. Sign up right after installing. The first account is the admin.
