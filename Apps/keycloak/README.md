---
site: https://www.keycloak.org/
source: https://github.com/keycloak/keycloak
screenshots: [Authentication flow]
keywords: [keycloak, sso, single sign-on, oidc, oauth, saml, identity, authentication, Okta, Auth0]
variables:
  - name: KC_BOOTSTRAP_ADMIN_PASSWORD
    group: Login
    default: ""
    description: >-
      The temporary admin password on first start. Leave it out to
      use the one made for you, shown in the CREDENTIALS box.
  - name: KC_HOSTNAME
    group: Server
    default: ""
    description: >-
      The public address, like https://sso.example.com, when
      Keycloak is behind a reverse proxy.
  - name: KC_PROXY_HEADERS
    group: Server
    default: ""
    description: >-
      Set to xforwarded behind a reverse proxy that sends
      X-Forwarded headers.
  - name: KC_DB
    group: Database
    default: "dev-file"
    description: >-
      dev-file keeps the built-in database in the data folder. Set
      postgres or mariadb with KC_DB_URL, KC_DB_USERNAME and
      KC_DB_PASSWORD to use your own.
  - name: KC_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much Keycloak logs.
---

# Keycloak

Keycloak is the open-source identity and access manager from the CNCF. It gives your apps single sign-on with OpenID Connect, OAuth 2 and SAML, with user accounts, groups, roles, two-factor sign-in, social logins and LDAP.

## Features

- Single sign-on with OpenID Connect OAuth 2 and SAML
- Users groups and roles in realms
- Two-factor sign-in and passkeys
- Social logins and identity brokering
- LDAP and Active Directory

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8108/admin/ and sign in as admin with that password.
3. Make a realm for your apps, add users and clients, then make a real admin and delete the temporary one.

## Before you install

The temporary admin password is in the CREDENTIALS box in the app's logs. It runs over plain http on your home network. Browsers need https for some features, so use a reverse proxy with https for anything else. Apps that sign in with Keycloak must reach it by your ZimaOS IP, not localhost.
