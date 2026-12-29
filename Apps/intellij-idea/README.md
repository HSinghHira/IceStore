---
site: https://www.jetbrains.com/idea/
source: https://github.com/linuxserver/docker-intellij-idea
screenshots: [Editor]
keywords: [intellij idea, ide, java, kotlin, jetbrains, code editor, programming]
variables:
  - name: CUSTOM_USER
    group: Login
    default: "zima"
    description: >-
      The username for the web desktop.
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start, shown
      in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# IntelliJ IDEA

IntelliJ IDEA is JetBrains' IDE for Java and Kotlin, with smart code completion, refactoring, a debugger and built-in tools for Git, build systems and databases. This app runs the desktop version of IntelliJ IDEA on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Code completion and refactoring
- Debugger and test runner
- Maven Gradle and Git built in
- Plugins from the JetBrains Marketplace
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7868 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Open or make a project in the home folder. Some features need a JetBrains licence.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7868` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
