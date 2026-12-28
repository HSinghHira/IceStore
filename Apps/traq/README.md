---
site: https://github.com/traPtitech/traQ
source: https://github.com/traPtitech/traQ
screenshots: [Channels and messages in light and dark themes]
keywords: [team chat, messenger, channels, Slack, Discord, Mattermost, stamps, bots]
variables:
  - name: TRAQ_ALLOWSIGNUP
    group: Accounts
    default: "false"
    description: >-
      true lets anyone who can open traQ make an account.
  - name: TRAQ_ORIGIN
    group: Network
    default: "http://localhost:3000"
    description: >-
      The address people open traQ at, for example http://[ZIMAOS-IP-ADDRESS]:8502
      or your https domain. Used in links traQ makes and for sign-in with other
      services.
  - name: TRAQ_EXTERNALAUTH_GITHUB_CLIENTID
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client ID, to sign in with GitHub. The callback is your
      origin plus /api/auth/github/callback.
  - name: TRAQ_EXTERNALAUTH_GITHUB_CLIENTSECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client secret.
  - name: TRAQ_EXTERNALAUTH_GITHUB_ALLOWSIGNUP
    group: Sign-in
    default: "false"
    description: >-
      true lets new people sign up with GitHub.
  - name: TRAQ_EXTERNALAUTH_OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect issuer URL, to sign in with your own identity provider.
  - name: TRAQ_EXTERNALAUTH_OIDC_CLIENTID
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client ID.
  - name: TRAQ_EXTERNALAUTH_OIDC_CLIENTSECRET
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client secret.
  - name: TRAQ_EXTERNALAUTH_OIDC_ALLOWSIGNUP
    group: Sign-in
    default: "false"
    description: >-
      true lets new people sign up through OpenID Connect.
  - name: TRAQ_IMAGING_MAXPIXELS
    group: Files
    default: "4096000"
    description: >-
      Largest image, in pixels, traQ makes thumbnails for. Higher needs more
      memory.
  - name: TRAQ_OGP_YOUTUBE_APIKEY
    group: Link previews
    default: ""
    description: >-
      YouTube Data API key for better YouTube link previews.
---

# traQ

traQ is a team chat made by traP, a student club at the Institute of Science Tokyo, where hundreds of members use it every day. People talk in a tree of channels, reply in threads, react with stamps (thousands of emoji plus your own), share files, pin messages, send direct messages and run bots and webhooks. It is fast in the browser and works as an app on phones.

## Features

- Channels in a tree, with threads and direct messages
- Stamps from all Unicode emoji, plus your own
- File sharing with image previews
- Pins, clips, bookmarks and unread tracking
- Bots, webhooks and an OAuth2 API
- Works as an installable web app on phones

## How to use

1. Open traQ and sign in as traq with the password from the app's log.
2. Create channels and invite your team from Settings, under Users.
3. To let people sign up by themselves, add the variable TRAQ_ALLOWSIGNUP=true in the app settings.

## Before you install

Sign in as traq with the password shown in the app's log. It is also saved in /DATA/AppData/traq/data/secrets.env with Ice- in front. New people can't sign up by themselves until you add TRAQ_ALLOWSIGNUP=true in the app settings. Otherwise the admin makes their accounts. The traQ interface is in Japanese.
