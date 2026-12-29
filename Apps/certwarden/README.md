---
site: https://www.certwarden.com/
source: https://github.com/gregtwallace/certwarden
screenshots: [Dashboard]
keywords: [cert warden, certificates, lets encrypt, acme, tls, ssl]
---

# Cert Warden

Cert Warden gets TLS certificates from Let's Encrypt and other ACME services in one place, renews them on time, and lets your other servers and apps fetch them through an API with keys, instead of each running its own ACME client.

## Features

- ACME certificates from Let's Encrypt and others
- DNS-01 and HTTP-01 challenges
- Automatic renewal
- API keys for clients to fetch certificates
- Web page to manage everything

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8306.
2. Sign in as admin with password password, then change it as asked.
3. Add an ACME account, a private key and a certificate.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8306 right after installing. Sign in as admin with the password password. Cert Warden makes you change it straight away.
