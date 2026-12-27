---
site: https://www.jetbrains.com/teamcity/
source: https://github.com/JetBrains/teamcity-docker-images
keywords: [teamcity, ci, cd, continuous integration, build server, jetbrains, pipelines]
---

# TeamCity

TeamCity is JetBrains' continuous integration and deployment server. It builds, tests and deploys your code with build chains, Kotlin or YAML pipelines and agents. The free On-Premises Professional licence covers 3 agents.

## Features

- Pipelines in the UI Kotlin or YAML
- Build chains and test history
- Works with Git GitHub GitLab and more
- Build agents on other machines
- Free for up to 3 agents

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7984.
2. Copy the super user token from the app's logs if the setup asks for it.
3. Pick the internal database, accept the licence and make the admin account.

## Before you install

It needs about 2 GB of memory and takes a few minutes on first start. Finish the setup right away; until then anyone on your network can. Builds need a TeamCity agent, which this app does not include.
