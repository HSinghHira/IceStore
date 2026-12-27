---
site: https://www.vaultproject.io/
source: https://github.com/hashicorp/vault
keywords: [vault, hashicorp, secrets, passwords, pki, encryption, keys]
---

# HashiCorp Vault

HashiCorp Vault keeps secrets such as passwords, API keys and certificates safe, controls who can read them, and keeps an audit log. It can also make short-lived database logins and act as a certificate authority. This app runs one Vault server with file storage and the web page on.

## Features

- Encrypted key-value secrets
- Policies and many sign-in methods
- Dynamic database logins
- PKI certificate authority
- Web page and API

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8311.
2. Initialise Vault and save the unseal keys and root token somewhere safe.
3. Unseal it with the keys and sign in with the root token.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8311 right after installing and initialise Vault, because the first person to do it gets the keys. Save the unseal keys and root token. Without them nobody can open the data. After every restart, Vault is sealed again and needs the unseal keys.
