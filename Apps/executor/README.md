---
site: https://executor.sh
source: https://github.com/UsefulSoftwareCo/executor
screenshots: [Add a source, Browse an API's tools]
keywords: [MCP, AI agents, tools, API gateway, OpenAPI, GraphQL, LLM]
variables:
  - name: EXECUTOR_TRUSTED_ORIGINS
    group: Server
    default: ""
    description: >-
      Other browser addresses allowed to sign in, comma separated
      (for example http://zimaos.local:8579).
  - name: EXECUTOR_ORG_NAME
    group: Organization
    default: "Default"
    description: >-
      Name of the one organization every user belongs to.
  - name: EXECUTOR_ORG_SLUG
    group: Organization
    default: "default"
    description: >-
      Short id of the organization.
  - name: EXECUTOR_ALLOW_LOCAL_NETWORK
    group: Sandbox
    default: "false"
    description: >-
      Set to true to let sandboxed code reach addresses on your
      home network.
  - name: EXECUTOR_DISABLE_AUTH_RATE_LIMIT
    group: Server
    default: "false"
    description: >-
      Set to true only when a proxy in front of Executor limits
      sign-in attempts.
  - name: EXECUTOR_ALLOW_STDIO_MCP
    group: Sandbox
    default: "false"
    description: >-
      Set to true to allow MCP servers that run commands inside
      the container. Only for people you trust.
---

# Executor

Executor gives your AI agents one MCP endpoint for all your tools. Add MCP servers, OpenAPI and GraphQL APIs as sources, keep their keys in one place, and let agents discover and call the tools they need with typed code that runs in a sandbox. Everything runs in one container with a SQLite file.

## Features

- One MCP server for every tool, with tool discovery and search
- Sources from MCP servers, OpenAPI specs and GraphQL APIs
- Secrets stored once and shared by every agent
- Typed code execution in a QuickJS sandbox
- Web UI to browse sources and try each tool
- Team accounts with invite links, sign-in with API keys and MCP OAuth

## How to use

1. In the app settings, set EXECUTOR_WEB_BASE_URL to http://[ZIMAOS-IP-ADDRESS]:8579 with your ZimaOS address.
2. Open http://[ZIMAOS-IP-ADDRESS]:8579 and create the admin account. The first person to sign up becomes the owner.
3. Click Add source and add an MCP server or API.
4. Add http://[ZIMAOS-IP-ADDRESS]:8579/mcp as an MCP server in your AI client.

## Before you install

In the app settings, change EXECUTOR_WEB_BASE_URL so it has your ZimaOS address in place of [ZIMAOS-IP-ADDRESS]. EXECUTOR_WEB_BASE_URL must be exactly the address you open in the browser, or sign-in is refused. After the first account, new people join only with invite links from the Admin page. More settings are in the Variables tab; add them in the app settings.
