---
site: https://www.ejbca.org/
source: https://github.com/Keyfactor/ejbca-ce
keywords: [certificate authority, pki, ca, x509, acme, scep, tls certificates, ssl]
variables:
  - name: DATABASE_JDBC_URL
    group: Database
    default: ""
    description: >-
      Use an outside MariaDB or PostgreSQL database instead of the built-in one,
      like jdbc:mariadb://host:3306/ejbca.
  - name: DATABASE_USER
    group: Database
    default: ""
    description: >-
      User for the outside database.
  - name: DATABASE_PASSWORD
    group: Database
    default: ""
    description: >-
      Password for the outside database.
  - name: TLS_SETUP_ENABLED
    group: Access
    default: "true"
    description: >-
      true makes a ManagementCA and lets the first visitor in to set up a
      superadmin. later skips the TLS setup.
  - name: HTTPSERVER_HOSTNAME
    group: Access
    default: ""
    description: >-
      The host name EJBCA uses for its own TLS certificate.
  - name: SMTP_DESTINATION
    group: Email
    default: "localhost"
    description: >-
      Your mail server for notification emails.
  - name: SMTP_DESTINATION_PORT
    group: Email
    default: "25"
    description: >-
      The mail server port.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      The sender address of notification emails.
  - name: SMTP_USERNAME
    group: Email
    default: "mail-client"
    description: >-
      Mail server user name.
  - name: SMTP_PASSWORD
    group: Email
    default: "gotmail"
    description: >-
      Mail server password.
  - name: LOG_LEVEL_APP
    group: Logs
    default: "INFO"
    description: >-
      Log level of EJBCA: DEBUG, INFO, WARN or ERROR.
---

# EJBCA Community

EJBCA Community Edition is a full certificate authority. It makes and signs certificates for your servers, devices, VPN and people, revokes them, and publishes revocation lists, with admin and self-service web pages and enrollment by ACME, SCEP, EST and REST. This app keeps everything in a built-in database in its data folder.

## Features

- Root and intermediate certificate authorities
- Certificate profiles and end entity profiles
- Revocation lists (CRL) and OCSP
- ACME, SCEP, EST, CMP and REST enrollment
- Admin web and RA self-service web

## How to use

1. Wait two or three minutes after installing while EJBCA starts.
2. Open https://[ZIMAOS-IP-ADDRESS]:8363/ejbca/adminweb/ and accept the browser warning.
3. Make a superadmin certificate for yourself and add it to the Super Administrator role.
4. Then create your own CA and certificate profiles.

## Before you install

The first start takes a few minutes. The address uses https with a self-signed certificate, so your browser shows a warning you can pass. Until you add a superadmin certificate, anyone who opens the admin page can manage your CA. Do that first, then remove public access in the Super Administrator role.
