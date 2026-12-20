---
site: https://lobehub.com
source: https://github.com/lobehub/lobehub
keywords: [ai, chat, llm, chatbot, agents, ChatGPT, Claude]
screenshots: [Chat, Model providers, Image understanding, Plugins]
services:
  - { name: LobeHub, path: /, icon: globe }
variables:
  - name: OPENAI_PROXY_URL
    group: AI providers
    default: ""
    description: >-
      Another OpenAI-compatible address, like https://api.example.com/v1.
  - name: OPENAI_MODEL_LIST
    group: AI providers
    default: ""
    description: >-
      Change the model list, like -all,+gpt-4o,+gpt-4o-mini.
  - name: ANTHROPIC_API_KEY
    group: AI providers
    default: ""
    description: >-
      An Anthropic (Claude) key for everyone.
  - name: GOOGLE_API_KEY
    group: AI providers
    default: ""
    description: >-
      A Google Gemini key for everyone.
  - name: DEEPSEEK_API_KEY
    group: AI providers
    default: ""
    description: >-
      A DeepSeek key for everyone.
  - name: OPENROUTER_API_KEY
    group: AI providers
    default: ""
    description: >-
      An OpenRouter key for everyone.
  - name: MISTRAL_API_KEY
    group: AI providers
    default: ""
    description: >-
      A Mistral key for everyone.
  - name: GROQ_API_KEY
    group: AI providers
    default: ""
    description: >-
      A Groq key for everyone.
  - name: ENABLED_OLLAMA
    group: AI providers
    default: ""
    description: >-
      Set to 1 to show Ollama as a provider for everyone.
  - name: OLLAMA_PROXY_URL
    group: AI providers
    default: ""
    description: >-
      Your Ollama address, like http://192.168.1.20:11434.
  - name: OLLAMA_MODEL_LIST
    group: AI providers
    default: ""
    description: >-
      Which Ollama models to show, like +llama3.2,+qwen2.5.
  - name: AUTH_ALLOWED_EMAILS
    group: Sign-in
    default: ""
    description: >-
      Only these emails can sign up and sign in, comma separated. Empty lets anyone sign up.
  - name: AUTH_DISABLE_EMAIL_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Set to 1 to turn off email and password sign-up (single sign-on only).
  - name: AUTH_EMAIL_VERIFICATION
    group: Sign-in
    default: ""
    description: >-
      Set to 1 to make new accounts confirm their email (needs a mail server).
  - name: AUTH_SSO_PROVIDERS
    group: Sign-in
    default: ""
    description: >-
      Single sign-on providers to show, comma separated, like github,google.
  - name: AUTH_GITHUB_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client ID.
  - name: AUTH_GITHUB_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client secret.
  - name: AUTH_GOOGLE_ID
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client ID.
  - name: AUTH_GOOGLE_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client secret.
  - name: EMAIL_SERVICE_PROVIDER
    group: Email
    default: ""
    description: >-
      nodemailer for your own mail server (SMTP), or resend.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Your mail server port.
  - name: SMTP_SECURE
    group: Email
    default: "false"
    description: >-
      Set to true for port 465.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: SMTP_PASS
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      The address emails are sent from.
  - name: SEARXNG_URL
    group: Features
    default: ""
    description: >-
      Your SearXNG address for web search, like http://192.168.1.20:8080.
  - name: DEFAULT_AGENT_CONFIG
    group: Features
    default: ""
    description: >-
      Default settings for new agents, like model=gpt-4o;provider=openai.
  - name: FEATURE_FLAGS
    group: Features
    default: ""
    description: >-
      Turn features on or off, like -welcome_suggest,-market.
  - name: PROXY_URL
    group: Features
    default: ""
    description: >-
      An HTTP proxy for calls to AI providers, like http://192.168.1.20:7890.
---

# LobeHub

LobeHub is a chat workspace for AI models. Talk to OpenAI, Anthropic, Google, DeepSeek, Ollama and dozens of other providers from one place, build agents with their own prompts and tools, and chat about your own files. Several people can each have an account. The database, file storage and Redis are built in, in one container.

## Features

- One chat app for many AI providers, including local Ollama models
- Agents with their own instructions, model and plugins
- Upload files and images and ask about them (knowledge base)
- Image making, voice input and read-aloud
- Accounts with email and password, or GitHub, Google and other sign-in
- Your chats and keys stay on your ZimaOS

## How to use

1. Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7156` with your ZimaOS IP before you install.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7156` and choose Sign up.
3. Make your account with an email and a password.
4. Open Settings, add the key of your AI provider, and start a chat.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7156`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7156`. Sign-in only works at exactly that address, and uploaded files are linked under it; until it is set, other devices see a page saying what to change. Anyone who can open the page can sign up, so list the allowed emails in `AUTH_ALLOWED_EMAILS` if others can reach it. Keys you put in the app settings (`OPENAI_API_KEY` and the others in the Variables tab) are shared by everyone; each person can also add their own in Settings. The first start takes about 3 minutes.
