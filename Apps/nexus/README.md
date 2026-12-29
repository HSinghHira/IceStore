---
site: https://www.sonatype.com/products/sonatype-nexus-oss
source: https://github.com/sonatype/nexus-public
screenshots: [Browse]
keywords: [nexus, artifact repository, maven, npm, docker registry, pypi, proxy, Artifactory]
variables:
  - name: INSTALL4J_ADD_VM_PARAMS
    group: Server
    default: "-Xms1g -Xmx2g -XX:MaxDirectMemorySize=2g -Djava.util.prefs.userRoot=/nexus-data/javaprefs"
    description: >-
      Java memory settings. Raise -Xmx for big installs.
---

# Nexus Repository

Nexus Repository Community Edition stores and serves your software packages. It hosts your own Maven, npm, PyPI, NuGet and other repositories and caches the public ones, so builds are faster and keep working offline.

## Features

- Maven npm PyPI NuGet Go and more
- Proxy caches of public registries
- Hosted repositories for your own packages
- Groups that join several repositories
- Users roles and cleanup policies

## How to use

1. Wait two or three minutes after the first start.
2. Open http://[ZIMAOS-IP-ADDRESS]:7922 and click Sign in. The username is admin.
3. The password is in /DATA/AppData/nexus/data/admin.password; open it in the Files app.
4. Follow the setup wizard to set a new password.

## Before you install

It needs about 3 GB of memory and takes two or three minutes to start. Sign in as admin with the password from /DATA/AppData/nexus/data/admin.password. The file is removed once you set a new password in the wizard.
