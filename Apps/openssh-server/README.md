---
site: https://www.openssh.com/
source: https://github.com/linuxserver/docker-openssh-server
keywords: [ssh, sftp, openssh, remote shell, rsync, terminal, tunnel]
variables:
  - name: USER_NAME
    group: Login
    default: "zima"
    description: >-
      The SSH username.
  - name: USER_PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start.
  - name: SUDO_ACCESS
    group: Login
    default: "false"
    description: >-
      Set to true to let the user run sudo.
  - name: PUBLIC_KEY_URL
    group: Keys
    default: ""
    description: >-
      A web address with public keys, like
      https://github.com/yourname.keys.
  - name: PUBLIC_KEY_DIR
    group: Keys
    default: ""
    description: >-
      A folder in the container holding only public keys.
  - name: LOG_STDOUT
    group: Logs
    default: ""
    description: >-
      Set to true to log to the app log instead of a file.
---

# OpenSSH Server

OpenSSH Server gives you an SSH login inside its own container. Use it for a shell, SFTP file transfer, rsync backups or SSH tunnels, and only the folders you give the app can be reached, not your whole server.

## Features

- SSH, SFTP and rsync
- Password or key sign-in
- Kept apart from the rest of the server
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Run ssh -p 8525 zima@[ZIMAOS-IP-ADDRESS] and sign in with that password.
3. Add your key to PUBLIC_KEY and set PASSWORD_ACCESS to false for key-only sign-in.

## Before you install

The SSH login is in the app's logs, in the box marked CREDENTIALS. Connect with: ssh -p 8525 zima@[ZIMAOS-IP-ADDRESS] This is an SSH port, not a web page.
