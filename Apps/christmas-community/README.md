---
site: https://github.com/Wingysam/Christmas-Community
source: https://github.com/Wingysam/Christmas-Community
keywords: [wish list, gifts, christmas, family, registry]
screenshots: [Family wish lists, A wish list]
variables:
  - name: LISTS_PUBLIC
    group: Wish lists
    default: "false"
    description: >-
      Set to true so people can see wish lists without signing in.
  - name: SINGLE_LIST
    group: Wish lists
    default: "false"
    description: >-
      Set to true so only the admin's list is used, for a wedding or birthday.
  - name: TABLE
    group: Wish lists
    default: "true"
    description: >-
      Set to false for the older card view.
  - name: MARKDOWN
    group: Wish lists
    default: "false"
    description: >-
      Set to true to allow Markdown in item notes (table view only).
  - name: GUEST_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      A password for a read-only guest view, opened with ?pw=your-password.
  - name: SESSION_MAX_AGE
    group: Sign-in
    default: "604800000"
    description: >-
      How long a sign-in lasts, in milliseconds. The default is one week.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Client ID for sign-in with Google, or with your OpenID Connect provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Client secret for that sign-in.
  - name: OIDC_PROVIDER_NAME
    group: Sign-in
    default: "Google"
    description: >-
      The name on the sign-in button.
  - name: OIDC_ISSUER
    group: Sign-in
    default: "https://accounts.google.com"
    description: >-
      Your provider's issuer address. Leave it for Google.
  - name: OIDC_AUTHORIZATION_URL
    group: Sign-in
    default: "https://accounts.google.com/o/oauth2/auth"
    description: >-
      Your provider's sign-in address. Leave it for Google.
  - name: OIDC_TOKEN_URL
    group: Sign-in
    default: "https://oauth2.googleapis.com/token"
    description: >-
      Your provider's token address. Leave it for Google.
  - name: OIDC_AUTO_CREATE_USER
    group: Sign-in
    default: "false"
    description: >-
      Set to true to make an account for anyone who signs in with the provider.
  - name: ROOT_URL
    group: Sign-in
    default: "/"
    description: >-
      The full address people use, like http://192.168.1.20:7318/, needed for
      single sign-on.
  - name: SHORT_TITLE
    group: Look
    default: "Christmas"
    description: >-
      The name used when the site is added to a phone home screen.
  - name: BULMASWATCH
    group: Look
    default: "default"
    description: >-
      A theme name from https://jenil.github.io/bulmaswatch, like darkly.
  - name: LANGUAGE
    group: Look
    default: "en-us"
    description: >-
      Page language, like de-de, fr-fr, es-es or nl-nl.
  - name: PFP
    group: Look
    default: "true"
    description: >-
      Set to false to turn profile pictures off.
  - name: PROXY_SERVER
    group: Server
    default: ""
    description: >-
      A proxy used to read shop pages when filling in item details.
  - name: TRUST_PROXY
    group: Server
    default: "loopback"
    description: >-
      Where to trust the X-Forwarded-For header from, for a reverse proxy.
  - name: UPDATE_CHECK
    group: Server
    default: "true"
    description: >-
      Set to false to hide update notices.
---

# Christmas Community

Christmas Community is a simple place for your family to share gift wish lists. Everyone adds what they want; the others mark what they will buy, so nobody gives the same present twice.

## Features

- A wish list for every family member
- Paste a shop link and the item name and picture are filled in
- Pledge an item so others know it is taken, kept secret from the owner
- Single-list mode for a wedding or birthday registry
- Guest password, sign-in with Google or OpenID Connect, and many languages and themes

## How to use

1. Open the app. The first page asks you to make the admin account.
2. In the admin settings, add your family members or send them a sign-up link.
3. Everyone adds items to their own list and pledges items on the others' lists.

## Before you install

Open `http://[ZIMAOS-IP-ADDRESS]:7318` right after installing: the first page makes the admin account, so do it before anyone else opens the address. Set `SITE_TITLE` to your family's name if you like. Lists, accounts and the sign-in secret are kept in `/DATA/AppData/christmas-community/data`. A guest password, single-list mode, Google sign-in, themes and languages are in the Variables tab and are added in the app settings. The app is ready about half a minute after it starts.
