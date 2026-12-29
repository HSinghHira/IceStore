---
site: https://github.com/fail2ban/fail2ban
source: https://github.com/linuxserver/docker-fail2ban
keywords: [fail2ban, security, firewall, brute force, intrusion prevention, ssh, ban, iptables]
variables:
  - name: VERBOSITY
    group: Logs
    default: "-vv"
    description: >-
      How much fail2ban writes to its log: -v, -vv, -vvv or -vvvv.
---

# fail2ban

fail2ban reads log files and, when one IP address fails to log in too many times, blocks it in the server firewall for a while. It comes with jails for SSH, Nginx, Nextcloud, Vaultwarden, Jellyfin, Home Assistant, Authelia and many more, all off until you turn them on. It runs on the host network, so it can block traffic to ZimaOS itself and to your apps. A small status page from IceStore shows whether it runs, what is left to set up and the end of its log.

## Features

- Bans IP addresses after failed logins
- Ready-made jails for many apps
- Protects ZimaOS itself and apps in containers
- Bans end by themselves after a while
- Status page with every jail and banned IP

## How to use

1. Install the app.
2. Find the jail for the service to protect in /DATA/AppData/fail2ban/config/fail2ban/jail.d, like sshd.conf.
3. Next to it, make a file with the same name ending in .local, like sshd.local, with [sshd] on the first line and enabled = true on the second. Add a logpath line when the log is somewhere else.
4. Restart the app. Open it to see the jail and any banned IPs.

## Before you install

fail2ban does nothing until you turn a jail on. Open the app after install to see how. It changes the firewall of your ZimaOS. Turn on only jails for services you use, and keep another way in. The jail files ending in .conf are replaced on every start. Put your changes in .local files.
