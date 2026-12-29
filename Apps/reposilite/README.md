---
site: https://reposilite.com/
source: https://github.com/dzikoysk/reposilite
screenshots: [Repository, Console, Storage settings]
keywords: [reposilite, maven, repository manager, java, gradle, artifacts, nexus]
variables:
  - name: ICESTORE_TOKEN_NAME
    group: Login
    default: "zima"
    description: >-
      Name of the manager token made on every start.
  - name: ICESTORE_TOKEN_SECRET
    group: Login
    default: ""
    description: >-
      Its secret. Leave it out to use the one made on first start, shown
      in the CREDENTIALS box.
  - name: JAVA_OPTS
    group: Server
    default: "-Xmx128M"
    description: >-
      Java options, like -Xmx512M for more memory.
---

# Reposilite

Reposilite is a light repository manager for Maven artifacts. Host your own Java, Kotlin and Gradle libraries, mirror Maven Central to save bandwidth, and manage access tokens in its web page.

## Features

- Maven repository for Java, Kotlin and Gradle
- Proxy and cache for Maven Central
- Access tokens with route permissions
- Web page to browse artifacts
- Small and fast

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8226 and sign in with the token name and secret.
3. Make your own tokens in the dashboard, then deploy with Maven or Gradle.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the manager token. That token works on every start. Make lasting tokens for your builds in the dashboard.
