---
site: https://request-inbox.com
source: https://github.com/jesusnoseq/request-inbox
keywords: [webhook, request bin, http inspector, api testing, mock server, RequestBin, webhook.site, Beeceptor]
services:
  - { name: Inboxes, path: /, icon: globe }
  - { name: API docs, path: /docs, icon: file-code }
variables:
  - name: ENABLE_LISTING_PUBLIC_INBOX
    group: Inboxes
    default: "true"
    description: >-
      Set to false to hide the list of public inboxes on the front page.
  - name: MAX_CALLBACKS
    group: Inboxes
    default: "3"
    description: >-
      How many callback URLs each inbox may forward to.
  - name: ENABLE_CALLBACK_URL_VALIDATION
    group: Callbacks
    default: "false"
    description: >-
      Set to true to check callback URLs against the allow and block rules
      below.
  - name: CALLBACK_ALLOWED_HOSTS
    group: Callbacks
    default: ""
    description: >-
      Hosts callbacks may go to, separated by commas. Empty allows every
      host.
  - name: CALLBACK_BLOCKED_HOSTS
    group: Callbacks
    default: ""
    description: >-
      Hosts callbacks may never go to, separated by commas.
  - name: CALLBACK_ALLOW_PRIVATE_IPS
    group: Callbacks
    default: "true"
    description: >-
      Set to false so callbacks can't reach private (home network)
      addresses.
  - name: ENABLE_CALLBACK_FOLLOW_REDIRECTS
    group: Callbacks
    default: "false"
    description: >-
      Set to true so callbacks follow redirects.
  - name: CALLBACK_TIMEOUT_SECONDS
    group: Callbacks
    default: "5"
    description: >-
      Seconds to wait for a callback to answer.
  - name: JWT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Key that signs sign-in tokens. Made on first start and kept in the
      data folder; don't change it afterwards.
  - name: LOGIN_GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client id, to turn on sign-in with GitHub (needs a
      public address).
  - name: LOGIN_GITHUB_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client secret.
  - name: LOGIN_GITHUB_CALLBACK
    group: Sign-in
    default: ""
    description: >-
      GitHub callback URL, like
      https://inbox.example.com/api/v1/auth/github/callback.
  - name: FRONTEND_APPLICATION_URL
    group: Sign-in
    default: ""
    description: >-
      The address people use, like https://inbox.example.com/. Needed for
      sign-in.
  - name: LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      DEBUG, INFO, WARN or ERROR.
---

# Request Inbox

Request Inbox gives you URLs that catch HTTP requests, so you can see exactly what a webhook, API client or device sends: method, headers, query and body, live as they arrive. Each inbox can send back the reply you choose and forward requests to other URLs.

## Features

- Make an inbox and get a URL that catches any HTTP request
- See method, headers, query and body of every request, live
- Choose the status, headers and body each inbox answers with
- Forward requests to up to three callback URLs
- Copy a request as a curl command
- REST API with OpenAPI docs at /docs

## How to use

1. Open Request Inbox from your dashboard.
2. Click to make a new inbox and copy its URL.
3. Send requests to that URL from your app or webhook and watch them arrive.

## Before you install

Request Inbox needs no setup: open `http://[ZIMAOS-IP-ADDRESS]:7562` and make an inbox. Inboxes made without signing in are public, so anyone who can reach the port can read the requests in them; keep the port inside your home network. Sign-in with GitHub or Google needs a public HTTPS address and an OAuth app of your own; its settings are in the Variables tab. This install's sign-in keys are made on first start and kept in `/DATA/AppData/request-inbox/data/.icestore-secrets`.
