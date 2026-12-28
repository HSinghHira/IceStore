---
site: https://davmail.sourceforge.net/
source: https://github.com/mguessan/davmail
keywords: [exchange, office 365, microsoft 365, imap, caldav, carddav, outlook, email gateway, ews]
---

# DavMail

DavMail is a gateway between Microsoft Exchange or Office 365 and standard protocols. Point Thunderbird, Apple Mail, Evolution or a phone at it and read mail over IMAP, send over SMTP, sync calendars and contacts over CalDAV and CardDAV, and search the global address list over LDAP, all while DavMail talks to Exchange (EWS) for you. Running it on ZimaOS gives every device at home one shared gateway.

## Features

- IMAP and POP3 mail from Exchange and Microsoft 365
- SMTP sending with a copy in Sent
- CalDAV calendars and CardDAV contacts
- LDAP access to the global address list
- Exchange Web Services and Office 365 sign-in modes
- Settings in one davmail.properties file

## How to use

1. Start the app once so it writes /DATA/AppData/davmail/config/davmail.properties.
2. Edit that file in the Files app: set davmail.mode and davmail.url for your Exchange or Microsoft 365 server, then restart the app.
3. In your mail app add an IMAP account at [ZIMAOS-IP-ADDRESS] port 8408 and SMTP port 8409, with your work email and password.
4. Add a CalDAV account at http://[ZIMAOS-IP-ADDRESS]:8407/users/you@company.com/calendar.

## Before you install

DavMail has no web page. Opening port 8407 in a browser asks for your Exchange login, which is normal. Settings live in /DATA/AppData/davmail/config/davmail.properties. For Microsoft 365 read the DavMail docs on sign-in modes, because the default interactive mode needs a desktop. Connections from your mail apps to DavMail are not encrypted, so use it only on your home network.
