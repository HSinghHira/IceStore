---
site: https://flowiseai.com/
source: https://github.com/FlowiseAI/Flowise
screenshots: [Agent flow]
keywords: [flowise, llm, ai agents, chatbot, rag, langchain, no code, workflows]
variables:
  - name: LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much Flowise logs: error, info or debug.
  - name: DISABLE_FLOWISE_TELEMETRY
    group: Server
    default: "false"
    description: >-
      Set to true to stop the anonymous usage report.
---

# Flowise

Flowise is a visual builder for AI agents and LLM apps. Drag blocks for models, tools, memory and document loaders together, then use the result as a chatbot, an API or an embedded chat widget.

## Features

- Drag-and-drop AI flows and agents
- OpenAI Anthropic Ollama and many more models
- Document loaders and vector stores for RAG
- Chat widget and API for every flow
- Users and workspaces

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7990 and make your admin account.
2. Add a model under Credentials, like an OpenAI key or your Ollama address.
3. Build a flow from a template and chat with it.

## Before you install

Open the page right after installing and make the admin account; until then anyone on your network can. Type Ollama and other local addresses with your ZimaOS IP, not localhost.
