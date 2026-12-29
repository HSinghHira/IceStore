---
site: https://rotki.com
source: https://github.com/rotki/rotki
screenshots: [Dashboard with total balance]
keywords: [crypto, portfolio tracker, taxes, accounting, bitcoin, ethereum, DeFi, CoinTracker, Koinly]
variables:
  - name: LOGTARGET
    group: Logs
    default: "file"
    description: >-
      Set to stdout to send the backend logs to the container log
      instead of files in /logs.
  - name: ROTKI_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Addresses of reverse proxies whose forwarded client address
      rotki trusts.
---

# rotki

rotki tracks your crypto and other assets across exchanges, blockchains and manual entries, and works out profit and loss for your tax reports. Your data stays on your server in an encrypted database that only your password opens.

## Features

- Balances from exchanges, many blockchains and manual entries in one dashboard
- Full history of trades, transfers and on-chain events, decoded for you
- Profit and loss reports with several cost basis methods, for taxes
- Staking, DeFi, airdrops and NFT views
- Statistics and net value charts over time
- An encrypted local database per user account

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8578 in your browser.
2. Click Create account and choose a user name and a strong password.
3. Add your exchange API keys and blockchain addresses.
4. Open the Dashboard to see your balances.

## Before you install

Your password encrypts your rotki database. There is no way to reset it, so write it down. Use read-only API keys for your exchanges. More settings are in the Variables tab; add them in the app settings.
