---
site: https://langfuse.com
source: https://github.com/langfuse/langfuse
keywords: [LLM, observability, tracing, prompts, evaluation, AI, OpenTelemetry, LangSmith, Helicone]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: AUTH_DISABLE_SIGNUP
    group: Accounts
    default: "false"
    description: >-
      Set to true so only invited people can make an account.
  - name: AUTH_DISABLE_USERNAME_PASSWORD
    group: Accounts
    default: "false"
    description: >-
      Set to true to allow only single sign-on.
  - name: LANGFUSE_DEFAULT_ORG_ID
    group: Accounts
    default: ""
    description: >-
      Organization every new user joins.
  - name: LANGFUSE_DEFAULT_ORG_ROLE
    group: Accounts
    default: "VIEWER"
    description: >-
      Role new users get in that organization.
  - name: AUTH_GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google sign-in client ID.
  - name: AUTH_GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google sign-in client secret.
  - name: AUTH_GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub sign-in client ID.
  - name: AUTH_GITHUB_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub sign-in client secret.
  - name: AUTH_CUSTOM_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Client ID of your own OpenID Connect provider.
  - name: AUTH_CUSTOM_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Client secret of your own OpenID Connect provider.
  - name: AUTH_CUSTOM_ISSUER
    group: Sign-in
    default: ""
    description: >-
      Issuer address of your own OpenID Connect provider.
  - name: AUTH_CUSTOM_NAME
    group: Sign-in
    default: ""
    description: >-
      Name on the sign-in button for your own provider.
  - name: SMTP_CONNECTION_URL
    group: Email
    default: ""
    description: >-
      SMTP address for invite and password emails, like smtp://user:pass@mail.example.com:587.
  - name: EMAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Address emails come from.
  - name: TELEMETRY_ENABLED
    group: Server
    default: "true"
    description: >-
      Set to false to stop sending anonymous usage numbers to Langfuse.
  - name: LANGFUSE_ENABLE_EXPERIMENTAL_FEATURES
    group: Server
    default: "false"
    description: >-
      Set to true to try new features early.
  - name: LANGFUSE_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much is written to the log.
  - name: LANGFUSE_INIT_ORG_NAME
    group: First start
    default: "My organization"
    description: >-
      Name of the organization made on the first start.
  - name: LANGFUSE_INIT_PROJECT_NAME
    group: First start
    default: "My project"
    description: >-
      Name of the project made on the first start.
---

# Langfuse

Langfuse is an open source platform for teams that build with large language models. It records every call your app makes (traces), lets you manage and version prompts, run test datasets and score answers by hand or with an AI judge. Everything upstream runs in six containers (PostgreSQL, ClickHouse, Redis, S3 storage, web and worker) runs here in one.

## Features

- Traces of every LLM call, with cost, speed and tokens
- Prompt management with versions and a playground
- Datasets and experiments to test changes
- Scores from people, rules or an AI judge
- SDKs for Python and JavaScript, OpenTelemetry, LangChain, LlamaIndex and more

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Sign in with the email and password from the app log.
3. Add the public and secret keys from the log to your app, with your PUBLIC_URL as the host.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7806`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. Langfuse needs about 4 GB of memory. The first account is made for you; its password is in the CREDENTIALS box in the app log.
