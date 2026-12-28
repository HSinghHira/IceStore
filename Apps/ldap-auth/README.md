---
site: https://github.com/nginxinc/nginx-ldap-auth
source: https://github.com/linuxserver/docker-ldap-auth
keywords: [ldap, active directory, nginx, authentication, login, single sign-on, auth_request]
variables:
  - name: FERNETKEY
    group: Security
    default: ""
    description: >-
      Your own key for the login cookie. Leave it out to make a new one on
      each start.
  - name: CERTFILE
    group: Security
    default: ""
    description: >-
      A certificate file, to serve the auth check over https.
  - name: KEYFILE
    group: Security
    default: ""
    description: >-
      The private key for CERTFILE.
---

# LDAP Auth

LDAP Auth lets nginx check people against an LDAP server, like Active Directory, LLDAP or OpenLDAP, before they reach an app. nginx asks this app with auth_request; it shows a login page and checks the username and password with LDAP. The LDAP details come from headers in your nginx settings.

## Features

- Login page for any app behind nginx
- Works with Active Directory, LLDAP, OpenLDAP and others
- Cookie encrypted with a key made per install
- Works with SWAG and Nginx Proxy Manager

## How to use

1. Point an nginx auth_request at http://[ZIMAOS-IP-ADDRESS]:8522/auth with your LDAP details in headers.
2. Send people who are not signed in to the login page at port 8521.
3. SWAG has ready-made ldap.conf files for this.

## Before you install

LDAP Auth does nothing on its own: it works with nginx (SWAG, Nginx Proxy Manager or your own). The nginx example is at github.com/nginxinc/nginx-ldap-auth in nginx-ldap-auth.conf.
