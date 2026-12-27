---
site: https://www.gocd.org/
source: https://github.com/gocd/gocd
keywords: [gocd, ci, cd, continuous delivery, pipelines, jenkins]
---

# GoCD

GoCD is a continuous integration and delivery server. It models your build and release steps as pipelines, shows the whole flow from commit to deploy, and runs the jobs on agents you connect.

## Features

- Pipelines from commit to deploy
- Value stream map
- Pipelines as code
- Agents on any machine
- Plugins for auth, artifacts and more

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8282.
2. Add a pipeline from your Git repository.
3. Connect at least one GoCD agent to run jobs.

## Before you install

The first start takes a minute or two. Open http://[ZIMAOS-IP-ADDRESS]:8282. GoCD has no login until you add an authorization plugin, so keep it on your home network. Jobs run on GoCD agents, which you install separately.
