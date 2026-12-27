---
site: https://phoenix.arize.com/
source: https://github.com/Arize-ai/phoenix
screenshots: [Trace detail, Compare experiments]
keywords: [phoenix, arize, llm observability, tracing, opentelemetry, evaluation, langsmith]
variables:
  - name: PHOENIX_ENABLE_AUTH
    group: Login
    default: "false"
    description: >-
      Set to true to ask for logins.
  - name: PHOENIX_SECRET
    group: Login
    default: ""
    description: >-
      A long random text used to sign logins, needed with
      PHOENIX_ENABLE_AUTH.
  - name: PHOENIX_DEFAULT_ADMIN_INITIAL_PASSWORD
    group: Login
    default: ""
    description: >-
      First password of the admin account when logins are on.
  - name: PHOENIX_SQL_DATABASE_URL
    group: Server
    default: ""
    description: >-
      A PostgreSQL address to use instead of SQLite.
---

# Arize Phoenix

Arize Phoenix is an open-source tool for watching and testing LLM apps. Send it OpenTelemetry traces from your app or agent to see every call, prompt and tool use, then run evaluations, build datasets and try prompts in the playground.

## Features

- Traces of LLM calls, tools and agents
- OpenTelemetry and OpenInference
- Evaluations and datasets
- Prompt playground
- Works with OpenAI, LangChain, LlamaIndex and more

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8192.
2. In your app, send traces to http://[ZIMAOS-IP-ADDRESS]:8192/v1/traces.
3. Watch the traces arrive in the project view.

## Before you install

Start the installation. It is ready in a few seconds. There is no login by default. Set PHOENIX_ENABLE_AUTH to true and PHOENIX_SECRET to a long random text to turn logins on.
