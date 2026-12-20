---
site: https://wealthfolio.app
source: https://github.com/wealthfolio/wealthfolio
keywords: [investments, portfolio, net worth, stocks, finance, wealth]
screenshots: [Dashboard, Retirement plan, Net worth]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: WF_AUTH_TOKEN_TTL_MINUTES
    group: Sign-in
    default: "60"
    description: >-
      How long you stay signed in, in minutes.
  - name: WF_SECRET_KEY
    group: Security
    default: ""
    description: >-
      Key that encrypts saved secrets. Leave blank: one is made on first
      start and kept in the data folder. Never change it later.
  - name: WF_DB_REQUIRE_ENCRYPTION
    group: Security
    default: "0"
    description: >-
      Set 1 to keep the database encrypted. Only for a new install.
  - name: WF_OIDC_ISSUER_URL
    group: OIDC
    default: ""
    description: >-
      Your OIDC provider's issuer address (Authentik, Pocket ID and the
      like). Set it with the client id to turn on OIDC sign-in.
  - name: WF_OIDC_CLIENT_ID
    group: OIDC
    default: ""
    description: >-
      The client id from your provider.
  - name: WF_OIDC_CLIENT_SECRET
    group: OIDC
    default: ""
    description: >-
      The client secret from your provider.
  - name: WF_OIDC_REDIRECT_URL
    group: OIDC
    default: ""
    description: >-
      The redirect address you registered at your provider.
  - name: WF_OIDC_ALLOWED_EMAILS
    group: OIDC
    default: ""
    description: >-
      Emails allowed to sign in, comma separated. Wealthfolio won't start
      with OIDC on and no allow list.
  - name: WF_OIDC_ALLOW_ANY
    group: OIDC
    default: ""
    description: >-
      Set true to let anyone your provider signs in use Wealthfolio.
  - name: WF_MCP_ENABLED
    group: AI
    default: "false"
    description: >-
      Set true so AI tools can read your portfolio over MCP.
  - name: WF_CORS_ALLOW_ORIGINS
    group: Address
    default: ""
    description: >-
      Other addresses allowed to call the API. Blank uses PUBLIC_URL.
  - name: WF_REQUEST_TIMEOUT_MS
    group: Network
    default: ""
    description: >-
      How long a request may take, in milliseconds.
---

# Wealthfolio

Wealthfolio tracks your investments, net worth and spending in one private place. Add your accounts and trades, and it shows your holdings, returns and how close you are to your goals.

## Features

- Portfolio tracking across many accounts and currencies
- Time-weighted and money-weighted returns
- Net worth with loans, mortgages and other assets
- Spending, budgets, goals and rebalancing plans
- CSV import, add-ons, and an AI assistant you can point at a local model

## How to use

1. Open the app log and find the password under CREDENTIALS.
2. Sign in, pick your main currency and add an account.
3. Add your trades by hand or import them from a CSV file.

## Before you install

Upstream Wealthfolio won't listen on the network without a password and a secret key. This image makes both on first start and keeps them in the data folder; the password is in the app log in the CREDENTIALS box, and you can pick your own with WEALTHFOLIO_PASSWORD (it is turned into the Argon2id hash Wealthfolio reads). PUBLIC_URL can stay on localhost at home; behind a reverse proxy, set it to your https address. Back up the data folder with its hidden .icestore files: the secret key there unlocks the API keys Wealthfolio saves. Brokerage sync (Wealthfolio Connect) is an optional paid service; manual entry and CSV import are free.
