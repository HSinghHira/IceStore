---
site: https://sillytavern.app
source: https://github.com/SillyTavern/SillyTavern
keywords: [ai, roleplay, chat, characters, llm, Character.AI]
screenshots: [Chat, API connection]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SILLYTAVERN_ENABLEUSERACCOUNTS
    group: Sign-in
    default: "false"
    description: >-
      Set true for separate user accounts, each with their own chats.
  - name: SILLYTAVERN_PERUSERBASICAUTH
    group: Sign-in
    default: "false"
    description: >-
      With user accounts on, let each user sign in with their own name and
      password at the browser prompt.
  - name: SILLYTAVERN_BASICAUTHMODE
    group: Sign-in
    default: "true"
    description: >-
      The browser password prompt. Keep true unless you use user accounts
      or a reverse proxy that signs people in.
  - name: SILLYTAVERN_WHITELISTMODE
    group: Sign-in
    default: "false"
    description: >-
      Only allow the addresses in config.yaml's whitelist.
  - name: SILLYTAVERN_SESSIONTIMEOUT
    group: Sign-in
    default: "-1"
    description: >-
      Sign people out after this many seconds of no use. -1 never does.
  - name: SILLYTAVERN_EXTENSIONS_ENABLED
    group: Extensions
    default: "true"
    description: >-
      Allow extensions.
  - name: SILLYTAVERN_ENABLESERVERPLUGINS
    group: Extensions
    default: "false"
    description: >-
      Load server plugins from the plugins folder.
  - name: SILLYTAVERN_ALLOWKEYSEXPOSURE
    group: Security
    default: "false"
    description: >-
      Let the page show saved API keys.
  - name: SILLYTAVERN_REQUESTPROXY_ENABLED
    group: Network
    default: "false"
    description: >-
      Send AI requests through a proxy.
  - name: SILLYTAVERN_REQUESTPROXY_URL
    group: Network
    default: ""
    description: >-
      The proxy address, like http://192.168.1.10:8080.
---

# SillyTavern

SillyTavern is a chat app for AI characters and stories. Connect it to the AI you use, from OpenAI, Claude or Gemini to models on your own computer, and chat with characters you make or import.

## Features

- Works with many AI services and with local models like Ollama and KoboldCpp
- Character cards, group chats and world info (lorebooks)
- Prompt control, presets and chat branching
- Image generation, speech, translation and web search
- Themes, extensions and a mobile-friendly layout

## How to use

1. Open the app log and find the password under CREDENTIALS.
2. Open SillyTavern and type the user name and password.
3. Pick your AI service in the API panel, add your key, and start chatting.

## Before you install

Upstream SillyTavern only answers the same machine (its IP whitelist) and won't listen on the network without a whitelist or a password. This image turns on its browser password instead, so any device on your network can use it: the user name is user and the password is made on first start, shown in the app log in the CREDENTIALS box. Set SILLYTAVERN_BASICAUTHUSER_PASSWORD to choose your own. SillyTavern only talks to AI; you need an API key for a service, or a local model server such as Ollama on your network. API keys you enter are kept in the data folder. Any setting in config.yaml can also be set as a variable named SILLYTAVERN_ plus the key in capitals, with dots turned into underscores.
