---
site: https://github.com/lldap/lldap
source: https://github.com/lldap/lldap
screenshots: [Users]
keywords: [lldap, ldap, users, groups, authentication, sso, active directory, authelia]
variables:
  - name: LLDAP_LDAP_BASE_DN
    group: LDAP
    default: "dc=example,dc=com"
    description: >-
      The base DN. Set it before the first start.
  - name: LLDAP_LDAP_USER_PASS
    group: Login
    default: ""
    description: >-
      The admin password on first start. Leave it out to use the
      one made for you.
  - name: LLDAP_HTTP_URL
    group: Server
    default: ""
    description: >-
      The address people use to open LLDAP, for password reset
      links.
  - name: LLDAP_SMTP_OPTIONS__ENABLE_PASSWORD_RESET
    group: Email
    default: "false"
    description: >-
      Set to true for password reset emails; also set
      LLDAP_SMTP_OPTIONS__SERVER, __PORT, __USER, __PASSWORD and
      __FROM.
---

# LLDAP

LLDAP is a light LDAP server for authentication. Manage users and groups on its web page, and let apps like Authelia, Nextcloud, Jellyfin, Gitea and many others check logins against it.

## Features

- Simple web page for users and groups
- LDAP for your apps to check logins
- Password reset by email
- Small and fast
- Example configs for many apps

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8109 and sign in as admin.
3. Add users and groups, then point your apps at ldap://[ZIMAOS-IP-ADDRESS]:8110 with base DN dc=example,dc=com.

## Before you install

The admin password is in the CREDENTIALS box in the app's logs. Apps reach LDAP on port 8110 with base DN dc=example,dc=com. Change LLDAP_LDAP_BASE_DN before the first start if you want another.
