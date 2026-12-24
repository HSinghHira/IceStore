---
site: https://www.litellm.ai
source: https://github.com/BerriAI/litellm
screenshots: [Teams, Audit logs]
keywords: [ai gateway, llm proxy, openai api, api keys, model router, usage tracking, OpenRouter, Portkey, Kong]
services:
  - { name: Admin UI, path: /ui, icon: monitor }
  - { name: API docs, path: /, icon: file-code }
variables:
  - name: LITELLM_MASTER_KEY
    group: Server
    default: ""
    description: >-
      The admin API key, starting with sk-. Made on first start; set it only
      to use your own.
  - name: LITELLM_SALT_KEY
    group: Server
    default: ""
    description: >-
      Encrypts provider keys saved in the database. Made on first start;
      never change it afterwards, or saved keys can't be read.
  - name: STORE_MODEL_IN_DB
    group: Server
    default: "True"
    description: >-
      Set to False to manage models only in config.yaml instead of the UI.
  - name: PROXY_BASE_URL
    group: Server
    default: ""
    description: >-
      The address people use, like https://ai.example.com. Needed for SSO
      sign-in and links in emails.
  - name: UI_USERNAME
    group: Server
    default: "admin"
    description: >-
      User name for the admin UI.
  - name: LITELLM_LOG
    group: Logs
    default: ""
    description: >-
      Set to DEBUG or INFO for more logs.
  - name: OPENAI_API_KEY
    group: Provider keys
    default: ""
    description: >-
      Your OpenAI key, used for models that don't have their own key.
  - name: ANTHROPIC_API_KEY
    group: Provider keys
    default: ""
    description: >-
      Your Anthropic key.
  - name: GEMINI_API_KEY
    group: Provider keys
    default: ""
    description: >-
      Your Google AI Studio (Gemini) key.
  - name: GROQ_API_KEY
    group: Provider keys
    default: ""
    description: >-
      Your Groq key.
  - name: MISTRAL_API_KEY
    group: Provider keys
    default: ""
    description: >-
      Your Mistral key.
  - name: DEEPSEEK_API_KEY
    group: Provider keys
    default: ""
    description: >-
      Your DeepSeek key.
  - name: OPENROUTER_API_KEY
    group: Provider keys
    default: ""
    description: >-
      Your OpenRouter key.
  - name: XAI_API_KEY
    group: Provider keys
    default: ""
    description: >-
      Your xAI (Grok) key.
  - name: OLLAMA_API_BASE
    group: Provider keys
    default: ""
    description: >-
      Address of your Ollama server, like http://192.168.1.20:11434.
  - name: AZURE_API_KEY
    group: Provider keys
    default: ""
    description: >-
      Your Azure OpenAI key.
  - name: AZURE_API_BASE
    group: Provider keys
    default: ""
    description: >-
      Your Azure OpenAI endpoint.
  - name: AZURE_API_VERSION
    group: Provider keys
    default: ""
    description: >-
      Azure OpenAI API version.
  - name: AWS_ACCESS_KEY_ID
    group: Provider keys
    default: ""
    description: >-
      AWS key id for Bedrock.
  - name: AWS_SECRET_ACCESS_KEY
    group: Provider keys
    default: ""
    description: >-
      AWS secret key for Bedrock.
  - name: AWS_REGION_NAME
    group: Provider keys
    default: ""
    description: >-
      AWS region for Bedrock, like us-east-1.
  - name: SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your email server, for invite and budget emails.
  - name: SMTP_PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      Your email server port.
  - name: SMTP_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      Email server user name.
  - name: SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      Email server password.
  - name: SMTP_SENDER_EMAIL
    group: Email (SMTP)
    default: ""
    description: >-
      The address emails come from.
  - name: GOOGLE_CLIENT_ID
    group: Sign in with SSO
    default: ""
    description: >-
      Google OAuth client id for admin UI sign-in.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign in with SSO
    default: ""
    description: >-
      Google OAuth client secret.
  - name: GENERIC_CLIENT_ID
    group: Sign in with SSO
    default: ""
    description: >-
      Client id of your own OIDC provider.
  - name: GENERIC_CLIENT_SECRET
    group: Sign in with SSO
    default: ""
    description: >-
      Client secret of your own OIDC provider.
  - name: GENERIC_AUTHORIZATION_ENDPOINT
    group: Sign in with SSO
    default: ""
    description: >-
      Authorization URL of your OIDC provider.
  - name: GENERIC_TOKEN_ENDPOINT
    group: Sign in with SSO
    default: ""
    description: >-
      Token URL of your OIDC provider.
  - name: GENERIC_USERINFO_ENDPOINT
    group: Sign in with SSO
    default: ""
    description: >-
      User info URL of your OIDC provider.
---

# LiteLLM

LiteLLM is an AI gateway. Your apps talk to one OpenAI-style API, and LiteLLM passes each call on to OpenAI, Anthropic, Gemini, Azure, Bedrock, Ollama or any of 100+ providers. Give each app or person its own virtual key with a budget and rate limit, and see every request and its cost in the admin UI. PostgreSQL is inside the container.

## Features

- One OpenAI-compatible API for 100+ model providers, local models included
- Add models and provider keys in the admin UI
- Virtual keys per app, person or team, with budgets and rate limits
- Spend and usage tracking, request logs and an audit log
- Fallbacks, retries and load balancing between models
- PostgreSQL built in; keys are encrypted with this install's salt key

## How to use

1. Open LiteLLM from your dashboard and go to /ui.
2. Sign in as admin with the password from the app's logs, in the box marked CREDENTIALS.
3. Add a model with its provider key under Models, then make a virtual key under Virtual Keys.
4. Point your apps at http://[ZIMAOS-IP-ADDRESS]:7568 with that key, like any OpenAI API.

## Before you install

Leave `ADMIN_PASSWORD` empty to get a random one. The admin password and the **master key** (the admin API key) are printed in the app's logs in the box marked CREDENTIALS. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7568/ui` as `admin`, add your models and provider keys, and make virtual keys for your apps. Apps use `http://[ZIMAOS-IP-ADDRESS]:7568` as their OpenAI base URL. If you prefer a config file, put `config.yaml` in `/DATA/AppData/litellm/data/litellm` and restart. The first start takes about 3 minutes. Provider keys, email and SSO are optional settings in the Variables tab.
