---
site: https://stackstorm.com
source: https://github.com/StackStorm/st2
screenshots: [Execution history in the web UI]
keywords: [automation, workflow, event-driven, runbooks, ChatOps, DevOps, IFTTT, Rundeck]
---

# StackStorm

StackStorm connects your tools and runs automation when things happen. Sensors watch for events (a webhook, a monitoring alert, a timer, a new file), rules decide what to do, and actions or multi-step workflows do it, from shell commands and Python scripts to calls into hundreds of services through packs from StackStorm Exchange. Every run is logged with its input and output, and you can run anything by hand from the web UI or the st2 command line.

## Features

- Sensors, triggers and rules for event-driven automation
- Workflows with branches, retries and parallel steps (Orquesta)
- Hundreds of integration packs from StackStorm Exchange
- Web UI to run actions and read every execution
- Encrypted key-value store for secrets
- ChatOps aliases and a full REST API and CLI

## How to use

1. Open StackStorm and sign in as st2admin with the password from the app's log.
2. Under Actions, run core.local with a shell command to try it.
3. Install packs with st2 pack install from the command line, then add rules that tie triggers to actions.

## Before you install

Sign in as st2admin with the password shown in the app's log. It is also saved in /DATA/AppData/stackstorm/data/secrets.env with Ice- in front. StackStorm runs many services and needs about 1.5 GB of memory while idle. Actions run inside this app's container as the user stanley. Its SSH key is in /DATA/AppData/stackstorm/data/ssh if you want actions to reach other machines.
