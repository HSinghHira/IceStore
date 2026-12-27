---
site: https://openbao.org/
source: https://github.com/openbao/openbao
keywords: [openbao, secrets, vault, hashicorp vault, passwords, api keys, pki, encryption]
variables:
  - name: BAO_AUTO_UNSEAL
    group: Security
    default: "true"
    description: >-
      Set to false to unseal by hand after every start, with the
      key in .icestore-init.txt.
  - name: BAO_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much OpenBao logs: trace, debug, info, warn or error.
---

# OpenBao

OpenBao is an open-source secrets manager, a community fork of HashiCorp Vault under the Linux Foundation. It stores and hands out passwords, API keys and certificates, makes short-lived database logins and encrypts data for your apps, with a web UI, a CLI and an API.

## Features

- Key-value secrets with versions
- Short-lived database and cloud logins
- Certificate authority (PKI)
- Encryption as a service (Transit)
- Policies tokens and many sign-in methods
- Web UI CLI and HTTP API

## How to use

1. Open the app's logs in ZimaOS and copy the ROOT TOKEN from the CREDENTIALS box.
2. Open http://[ZIMAOS-IP-ADDRESS]:7996/ui/, pick Token and paste it.
3. Turn on a secrets engine, like KV, and add your first secret.

## Before you install

OpenBao is set up and unsealed for you on first start. The root token is in the CREDENTIALS box in the app's logs. The unseal key is kept in /DATA/AppData/openbao/data/.icestore-init.txt so it can unseal itself after a restart. Keep that folder private, or set BAO_AUTO_UNSEAL to false and unseal by hand. Plain http is fine on your home network. Use a reverse proxy with https for anything else.
