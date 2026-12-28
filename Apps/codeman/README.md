---
site: https://getcodeman.com
source: https://github.com/Ark0N/Codeman
screenshots: [Agent session dashboard, Many agents side by side, Session tabs and plan usage]
keywords: [AI coding, coding agent, Claude Code, Codex, Gemini CLI, OpenCode, tmux, web terminal]
variables:
  - name: CODEMAN_ALLOWED_HOSTS
    group: Network
    default: ""
    description: >-
      Extra host names allowed to open the dashboard, comma separated, for a
      reverse proxy with your own domain. Addresses like the ZimaOS IP always
      work.
  - name: CODEMAN_MAX_SESSIONS
    group: Limits
    default: ""
    description: >-
      Most agent sessions at the same time.
  - name: CODEMAN_MULTIUSER
    group: Security
    default: ""
    description: >-
      1 turns on named logins with a space for each person.
  - name: GEMINI_API_KEY
    group: Agents
    default: ""
    description: >-
      API key for Gemini CLI.
  - name: ANTHROPIC_API_KEY
    group: Agents
    default: ""
    description: >-
      API key for Claude Code, if you don't sign in with a subscription.
  - name: OPENAI_API_KEY
    group: Agents
    default: ""
    description: >-
      API key for Codex, if you don't sign in with ChatGPT.
---

# Codeman

Codeman is a self-hosted mission control for AI coding agents. It starts Claude Code, Codex, Gemini CLI or OpenCode in tmux sessions and shows them in a web dashboard you can reach from any browser or phone, with live terminals, many sessions side by side, respawn loops for long tasks and history that survives restarts.

## Features

- Run Claude Code, Codex, Gemini CLI and OpenCode from a browser
- Many agent sessions side by side with live terminals
- Sessions keep running in tmux across restarts and dropped connections
- Respawn loops and token tracking for long tasks
- Works well on phones, with QR code sign-in
- Password protected dashboard

## How to use

1. Open Codeman and sign in with admin and the password from the log.
2. Create a case (a project folder) and start a session with the agent you want.
3. Sign in to the agent the first time it asks, in the session's terminal.

## Before you install

Sign in with the user admin. The password is made on the first start, shown in the app's log and saved in /DATA/AppData/codeman/home/.icestore-secrets.env as CODEMAN_PASSWORD. Each agent asks you to sign in or for an API key the first time you start it.
