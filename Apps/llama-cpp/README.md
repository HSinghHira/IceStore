---
site: https://github.com/ggml-org/llama.cpp
source: https://github.com/ggml-org/llama.cpp
keywords: [llama.cpp, llm, local ai, gguf, openai api, chat, ollama]
variables:
  - name: LLAMA_ARG_MODEL
    group: Models
    default: ""
    description: >-
      A path to a GGUF file in /models, instead of a Hugging Face repo.
  - name: LLAMA_API_KEY
    group: API
    default: ""
    description: >-
      A key that callers must send. Leave it blank for no key.
  - name: LLAMA_ARG_THREADS
    group: Models
    default: ""
    description: >-
      The number of processor threads to use.
---

# llama.cpp Server

llama.cpp runs large language models on ordinary processors, fast. Its server loads a GGUF model and offers a chat web page and an OpenAI-compatible API, so other apps can use your local model. By default this app downloads a small Gemma model on first start.

## Features

- Runs GGUF models on the processor
- Built-in chat page
- OpenAI-compatible API
- Downloads models from Hugging Face
- Small and fast

## How to use

1. Pick a model with LLAMA_ARG_HF_REPO in the app settings, or keep the small default.
2. Wait for the download, then open http://[ZIMAOS-IP-ADDRESS]:8336.
3. Point other apps at http://[ZIMAOS-IP-ADDRESS]:8336/v1.

## Before you install

The first start downloads the model, which can take a few minutes. Open http://[ZIMAOS-IP-ADDRESS]:8336 after that. Bigger models need more memory; raise the memory limit for them.
