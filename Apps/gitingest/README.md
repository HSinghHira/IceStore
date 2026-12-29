---
site: https://gitingest.com
source: https://github.com/coderamp-labs/gitingest
screenshots: [Home]
keywords: [llm, prompt, codebase, git, repository digest, ai context, code to text, repomix]
variables:
  - name: GITHUB_TOKEN
    group: GitHub
    default: ""
    description: >-
      A GitHub personal access token
  - name: GITINGEST_METRICS_ENABLED
    group: Metrics
    default: ""
    description: >-
      Set to true to turn on the Prometheus metrics server.
  - name: GITINGEST_METRICS_HOST
    group: Metrics
    default: "127.0.0.1"
    description: >-
      The address the metrics server listens on.
  - name: GITINGEST_METRICS_PORT
    group: Metrics
    default: "9090"
    description: >-
      The port of the metrics server.
---

# Gitingest

Gitingest turns a Git repository into a single text digest of its code: a folder tree, then every file, ready to paste into ChatGPT, Claude or a local model. Paste a GitHub link, pick what to leave out, and copy or download the result.

## Features

- Works with any public Git repository, and private GitHub ones with a token
- Folder tree plus the contents of every file in one text
- Include or exclude files by pattern and by size
- Shows the size of the digest in tokens
- Swap hub for ingest in a GitHub link to jump straight to it

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8569 in your browser.
2. Paste a repository link, like https://github.com/owner/repo.
3. Set what to exclude and the largest file size, then click Ingest.
4. Copy the digest or download it, and paste it into your AI chat.

## Before you install

Gitingest has no login, so anyone on your network can use it. For private GitHub repositories, tick Private Repository and paste a GitHub token, or set GITHUB_TOKEN in the app settings. More settings are in the Variables tab; add them in the app settings.
