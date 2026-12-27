---
site: https://www.promptfoo.dev/
source: https://github.com/promptfoo/promptfoo
screenshots: [Eval results]
keywords: [promptfoo, llm testing, prompt evaluation, red teaming, ai, benchmarks]
variables:
  - name: OPENAI_API_KEY
    group: Providers
    default: ""
    description: >-
      An OpenAI key, used by evaluations run from the web page.
  - name: ANTHROPIC_API_KEY
    group: Providers
    default: ""
    description: >-
      An Anthropic key, used by evaluations run from the web page.
---

# promptfoo

promptfoo tests and compares prompts, models and LLM apps. Run evaluations from the command line and share the results to this web viewer, where you can compare outputs side by side, see scores and track changes over time.

## Features

- Side-by-side comparison of outputs
- Scores, assertions and grading
- Red-team and security tests
- History of evaluations
- Works with most model providers

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8193.
2. On your computer, set PROMPTFOO_REMOTE_API_BASE_URL and PROMPTFOO_REMOTE_APP_BASE_URL to http://[ZIMAOS-IP-ADDRESS]:8193.
3. Run promptfoo eval and then promptfoo share to see the results here.

## Before you install

Start the installation. It is ready in a few seconds. There is no login. Keep it on your home network. Results are kept in /DATA/AppData/promptfoo/data.
