---
site: https://vibekanban.com
source: https://github.com/BloopAI/vibe-kanban
screenshots: [Board with an agent working on a task, Issues board, Workspace with the agent log and diff]
keywords: [AI coding, coding agents, kanban, Claude Code, Codex, Gemini CLI, git worktrees, Cursor]
variables:
  - name: VK_USERNAME
    group: Sign-in
    default: "admin"
    description: >-
      User name for the sign-in in front of Vibe Kanban.
  - name: VK_ALLOWED_HOSTS
    group: Network
    default: ""
    description: >-
      Host names you open Vibe Kanban through besides IP addresses, comma
      separated (for example vk.example.com behind a reverse proxy).
  - name: VK_ALLOWED_ORIGINS
    group: Network
    default: ""
    description: >-
      Full origins allowed to call the API behind a reverse proxy, for example
      https://vk.example.com.
  - name: ANTHROPIC_API_KEY
    group: Agents
    default: ""
    description: >-
      API key Claude Code uses instead of a sign-in.
  - name: OPENAI_API_KEY
    group: Agents
    default: ""
    description: >-
      API key Codex uses instead of a sign-in.
  - name: GEMINI_API_KEY
    group: Agents
    default: ""
    description: >-
      API key Gemini CLI uses instead of a sign-in.
  - name: GITHUB_TOKEN
    group: Agents
    default: ""
    description: >-
      GitHub token for cloning private repositories and opening pull requests.
---

# Vibe Kanban

Vibe Kanban is a board for working with AI coding agents. You write tasks as cards, start Claude Code, Codex, Gemini CLI, OpenCode or another agent on a card, and each one works in its own git worktree so several can run at once. You follow each agent live, read its diff, leave review comments, and merge or open a pull request when it is done. This app runs the board on your server with the agents installed and a sign-in in front of it.

## Features

- Tasks on a kanban board, each run by a coding agent
- Claude Code, Codex, Gemini CLI and OpenCode included
- Each attempt in its own git worktree and branch
- Live agent logs and a diff view with review comments
- Merge, rebase or open a GitHub pull request
- MCP server so agents can create and update tasks

## How to use

1. Open Vibe Kanban and sign in as admin with the password from the app's log.
2. Give an agent its key: add ANTHROPIC_API_KEY, OPENAI_API_KEY or GEMINI_API_KEY in the app settings.
3. Clone or create a git repository under /data/repos, add it as a project and start a task.

## Before you install

A sign-in protects the board, because the agents can run any command in this app's container. The password is in the app's log and in /DATA/AppData/vibe-kanban/data/secrets.env. Agents run in this container with full permissions inside it. Only give them repositories you are happy for them to change. Put your repositories in /DATA/AppData/vibe-kanban/data/repos, which is /data/repos inside the app.
