---
source: https://github.com/ItzCrazyKns/Vane
keywords: [ai, search engine, answer engine, research, Perplexity, Perplexica]
screenshots: [Answer with sources, Home]
services:
  - { name: Web App, path: /, icon: globe }
---

# Vane

Vane, formerly Perplexica, is a private alternative to Perplexity. Ask a question and it searches the web with its own built-in SearxNG, reads the pages and writes an answer with sources. Use local models with Ollama or cloud ones like OpenAI, Claude, Gemini and Groq.

## Features

- Answers with cited sources, from a private built-in SearxNG
- Ollama, OpenAI, Anthropic, Gemini, Groq and more
- Focus modes for academic papers, YouTube, Reddit, writing and more
- Image and video search, and questions about uploaded files
- Search history kept on your server

## How to use

1. Open Vane and pick your AI provider in the setup screen.
2. For Ollama on ZimaOS, use http://[ZIMAOS-IP-ADDRESS]:6844 as the address.
3. Ask a question.

## Before you install

Vane has no login. Anyone who can reach port 7058 can ask questions with your API keys, so keep it on your home network.

It needs an AI model. Use cloud keys (OpenAI, Anthropic, Gemini, Groq) or Ollama on your ZimaOS at http://[ZIMAOS-IP-ADDRESS]:6844.

Web search uses the SearxNG that comes inside the image, so there is nothing else to install.
