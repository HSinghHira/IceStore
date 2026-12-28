---
site: https://vllm.ai/
source: https://github.com/vllm-project/vllm
keywords: [AI, llm, inference, openai api, local ai, qwen, llama, Ollama]
variables:
  - name: VLLM_API_KEY
    group: Security
    default: ""
    description: >-
      Your own API key. Blank uses the one made on the first start.
  - name: VLLM_ARGS
    group: Model
    default: ""
    description: >-
      Extra vllm serve options, e.g. --max-model-len 4096
  - name: VLLM_CPU_KVCACHE_SPACE
    group: Memory
    default: "4"
    description: >-
      GB of memory for the KV cache.
  - name: VLLM_CPU_OMP_THREADS_BIND
    group: Memory
    default: "auto"
    description: >-
      CPU cores to use, e.g. 0-3.
  - name: HF_TOKEN
    group: Model
    default: ""
    description: >-
      Hugging Face token for gated models.
---

# vLLM (CPU)

vLLM is the fast inference and serving engine used to run large language models in production. It downloads a model from Hugging Face and serves it behind an OpenAI-compatible API (chat, completions, embeddings), with continuous batching so several apps can use it at once. This is the official CPU build, for ZimaOS machines without an NVIDIA GPU; small models work best.

## Features

- OpenAI-compatible chat, completions and embeddings API
- Any supported Hugging Face model
- Continuous batching for many requests at once
- Tool calling and structured output
- Official CPU build for x86 and ARM
- API key made for each install

## How to use

1. Pick a small model in VLLM_MODEL (the default Qwen2.5 0.5B is a good first test).
2. Start the app and wait for the model download (watch the app log).
3. Copy the API key from the CREDENTIALS box.
4. Point Open WebUI or any OpenAI client at http://[ZIMAOS-IP-ADDRESS]:8426/v1 with that key.

## Before you install

This is the CPU build, so use small models (up to a few billion parameters). Large models need a GPU and much more memory. Gated models need a Hugging Face token in HF_TOKEN. The API key is in the CREDENTIALS box of the app log.
