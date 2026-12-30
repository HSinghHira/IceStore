---
source: https://github.com/egzola/otp-shelter
screenshots: [Accounts, Unlock]
keywords: [2FA, TOTP, authenticator, one-time password, two-factor, Google Authenticator, Authy, 2FAuth]
---

# OTP-Shelter

OTP-Shelter is a self-hosted TOTP authenticator. Your two-factor accounts live in a vault encrypted with AES-256-GCM and a key made from your master password, on your own server. Add accounts from otpauth links, search them, copy codes with one click and keep an encrypted backup.

## Features

- Encrypted TOTP vault protected by your master password
- SHA-1, SHA-256 and SHA-512, with 6 or 8 digit codes
- Add accounts from otpauth links
- Search, hide, show and copy codes
- Encrypted backup and restore
- Session timeout and sign-in rate limits

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8684 in your browser.
2. Choose a master password to create your vault.
3. Add your first account with its otpauth link or secret.

## Before you install

The first person to open the page sets the master password. Do it right after you install. If you forget it, the vault can not be opened.
