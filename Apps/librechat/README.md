---
site: https://www.librechat.ai
source: https://github.com/LibreChat-AI/LibreChat
keywords: [ai chat, chatbot, llm, openai, claude, gemini, ollama, agents, mcp, ChatGPT]
services:
  - { name: LibreChat, path: /, icon: globe }
variables:
  - name: OPENAI_API_KEY
    group: AI providers
    default: "user_provided"
    description: >-
      Your OpenAI API key, shared by everyone. Leave it out so each person
      types their own key in the chat window.
  - name: ANTHROPIC_API_KEY
    group: AI providers
    default: "user_provided"
    description: >-
      Your Anthropic (Claude) API key, shared by everyone. Leave it out so each
      person types their own key.
  - name: GOOGLE_KEY
    group: AI providers
    default: "user_provided"
    description: >-
      Your Google Gemini API key, shared by everyone. Leave it out so each
      person types their own key.
  - name: ENDPOINTS
    group: AI providers
    default: ""
    description: >-
      Only show these providers, separated by commas, like
      openAI,anthropic,google,agents. Leave it out to show every one that is
      set up.
  - name: CONFIG_PATH
    group: AI providers
    default: ""
    description: >-
      Path to a librechat.yaml file for custom endpoints (Ollama, OpenRouter,
      Groq ...). A librechat.yaml in the app's data folder is used by itself,
      so most people never set this.
  - name: ALLOW_REGISTRATION
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so nobody else can make an account.
  - name: ALLOW_EMAIL_LOGIN
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false to allow only sign-in with Google, GitHub or OpenID.
  - name: ALLOW_UNVERIFIED_EMAIL_LOGIN
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so people must click the link in a confirmation email
      first (needs email set up).
  - name: ALLOW_PASSWORD_RESET
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true to show "Forgot password" (needs email set up).
  - name: ALLOW_SHARED_LINKS
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false to stop people from sharing conversations by link.
  - name: ALLOW_SHARED_LINKS_PUBLIC
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so shared links open without signing in.
  - name: SESSION_EXPIRY
    group: Sign-up and accounts
    default: "900000"
    description: >-
      How long a sign-in stays fresh before it is renewed, in milliseconds.
  - name: REFRESH_TOKEN_EXPIRY
    group: Sign-up and accounts
    default: "604800000"
    description: >-
      How long people stay signed in, in milliseconds. The default is 7 days.
  - name: SESSION_COOKIE_SECURE
    group: Sign-up and accounts
    default: ""
    description: >-
      true or false. Left out, sign-in cookies are marked secure only when
      PUBLIC_URL starts with https, so sign-in works over plain http.
  - name: ALLOW_SOCIAL_LOGIN
    group: Sign in with Google, GitHub or OpenID
    default: "false"
    description: >-
      Set to true to show the buttons for the providers set up below.
  - name: ALLOW_SOCIAL_REGISTRATION
    group: Sign in with Google, GitHub or OpenID
    default: "false"
    description: >-
      Set to true so new people can make an account with those buttons.
  - name: GOOGLE_CLIENT_ID
    group: Sign in with Google, GitHub or OpenID
    default: ""
    description: >-
      Client ID of your Google OAuth app. Its redirect URL is PUBLIC_URL
      followed by /oauth/google/callback.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign in with Google, GitHub or OpenID
    default: ""
    description: >-
      Client secret of your Google OAuth app.
  - name: GITHUB_CLIENT_ID
    group: Sign in with Google, GitHub or OpenID
    default: ""
    description: >-
      Client ID of your GitHub OAuth app. Its callback URL is PUBLIC_URL
      followed by /oauth/github/callback.
  - name: GITHUB_CLIENT_SECRET
    group: Sign in with Google, GitHub or OpenID
    default: ""
    description: >-
      Client secret of your GitHub OAuth app.
  - name: OPENID_CLIENT_ID
    group: Sign in with Google, GitHub or OpenID
    default: ""
    description: >-
      Client ID from your OpenID provider (Authentik, Keycloak, Pocket ID
      ...). Its redirect URL is PUBLIC_URL followed by /oauth/openid/callback.
  - name: OPENID_CLIENT_SECRET
    group: Sign in with Google, GitHub or OpenID
    default: ""
    description: >-
      Client secret from your OpenID provider.
  - name: OPENID_ISSUER
    group: Sign in with Google, GitHub or OpenID
    default: ""
    description: >-
      Issuer address of your OpenID provider, like
      https://auth.example.com/application/o/librechat/.
  - name: OPENID_SESSION_SECRET
    group: Sign in with Google, GitHub or OpenID
    default: ""
    description: >-
      Any long random text; needed when OpenID sign-in is on.
  - name: OPENID_SCOPE
    group: Sign in with Google, GitHub or OpenID
    default: "openid profile email"
    description: >-
      Scopes asked from your OpenID provider.
  - name: OPENID_BUTTON_LABEL
    group: Sign in with Google, GitHub or OpenID
    default: ""
    description: >-
      Text on the OpenID sign-in button.
  - name: EMAIL_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your email server, like smtp.gmail.com. Leave it out and no emails are
      sent.
  - name: EMAIL_PORT
    group: Email (SMTP)
    default: "25"
    description: >-
      Your email server port, usually 465 or 587.
  - name: EMAIL_ENCRYPTION
    group: Email (SMTP)
    default: ""
    description: >-
      tls or starttls. Leave it out to pick by port.
  - name: EMAIL_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      Login for your email server.
  - name: EMAIL_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      Password for your email server.
  - name: EMAIL_FROM
    group: Email (SMTP)
    default: "noreply@librechat.ai"
    description: >-
      Address emails are sent from.
  - name: EMAIL_FROM_NAME
    group: Email (SMTP)
    default: ""
    description: >-
      Name emails are sent from.
  - name: APP_TITLE
    group: Look
    default: "LibreChat"
    description: >-
      Name shown in the browser tab and on the sign-in page.
  - name: CUSTOM_FOOTER
    group: Look
    default: ""
    description: >-
      Your own footer text under the chat box.
  - name: HELP_AND_FAQ_URL
    group: Look
    default: "https://librechat.ai"
    description: >-
      Where the Help and FAQ menu item points. Set to / to hide it.
  - name: SEARCH
    group: Features
    default: "true"
    description: >-
      Set to false to turn off searching your conversations.
  - name: DEBUG_LOGGING
    group: Logs
    default: "false"
    description: >-
      Set to true for detailed logs in the logs folder.
  - name: MONGO_CACHE_GB
    group: Server
    default: "0.5"
    description: >-
      Memory MongoDB may use for its cache, in GB.
  - name: CREDS_KEY
    group: Server
    default: ""
    description: >-
      Key that encrypts saved API keys (64 hex characters). Made on the first
      start and kept in secrets.env; set it only to move an existing
      LibreChat here, and never change it afterwards.
  - name: CREDS_IV
    group: Server
    default: ""
    description: >-
      Goes with CREDS_KEY (32 hex characters). Made on the first start; never
      change it afterwards.
---

# LibreChat

LibreChat is a ChatGPT-style chat app for many AI providers at once. Switch between OpenAI, Anthropic, Google, local models and any OpenAI-compatible service in the same conversation, and share it with your family or team with separate accounts. MongoDB and Meilisearch run inside the container, with keys made for this install.

## Features

- OpenAI, Anthropic, Google, Azure, AWS Bedrock, OpenRouter, Ollama and other OpenAI-compatible endpoints
- Agents with tools, MCP servers, code interpreter and file uploads
- Search across all your conversations
- Presets, prompt library, conversation branching and sharing
- Accounts with sign-up, email login and optional Google, GitHub or OpenID sign-in
- Each person can add their own API keys in the chat window

## How to use

1. Open LibreChat from your dashboard.
2. Click Sign up and make your account. The first account becomes the admin.
3. Pick a provider at the top, then click the key icon and paste your API key.
4. Start chatting.

## Before you install

Nothing has to be set. Change `localhost` in `PUBLIC_URL` to your ZimaOS IP, like `http://192.168.1.20:7470` (or your https domain), so links in emails and sign-in with Google, GitHub or OpenID work. The first start takes about two minutes. Make your account right away: the first one becomes the admin. Then set `ALLOW_REGISTRATION=false` if nobody else should sign up.

API keys: by default OpenAI, Anthropic and Google are set to "user_provided", so each person pastes their own key in the chat window. Add `OPENAI_API_KEY`, `ANTHROPIC_API_KEY` or `GOOGLE_KEY` in the app settings to share one key with everyone.

Local models and other providers (Ollama, OpenRouter, Groq, Mistral ...) are set up in a `librechat.yaml` file: put it in the app's data folder (`/DATA/AppData/librechat/data/librechat.yaml`) and restart the app. The [custom endpoints guide](https://www.librechat.ai/docs/configuration/librechat_yaml) has examples. Ollama on the same ZimaOS is reached at `http://[ZIMAOS-IP-ADDRESS]:11434/v1`.

MongoDB 8 runs inside the container. On Intel and AMD it needs a CPU with AVX (most PCs from 2011 on; not the ZimaBoard 1), and on ARM an ARMv8.2 CPU (not the Raspberry Pi 4). The container runs privileged so MongoDB's own filesystem can be set up inside it. The RAG API (chat with documents through embeddings) and the admin panel are not included. Every other setting is in the Variables tab; add it in the app settings and restart.
