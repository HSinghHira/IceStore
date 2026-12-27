---
site: https://jfa-go.com
source: https://github.com/hrfee/jfa-go
screenshots: [Accounts, Invites, My Account, Sign-up]
keywords: [jellyfin, emby, invites, user management, password reset, sign-up, media server, Wizarr]
---

# jfa-go

jfa-go is a user manager for Jellyfin (and Emby). Send invite links so friends and family can make their own accounts, reset their own passwords and keep their contact details up to date, without you doing it for them.

## Features

- Invite links that make Jellyfin accounts, limited by time or number of uses
- Profiles that apply library access and other Jellyfin settings on sign-up
- Password resets that people do themselves
- Account expiry, with reminders by email, Discord, Telegram or Matrix
- A "My Account" page for each user, and referral invites
- Manage many Jellyfin users at once and send announcements

## How to use

1. Open jfa-go from the your dashboard. The setup wizard opens the first time.
2. Enter your Jellyfin address, like http://[ZIMAOS-IP-ADDRESS]:8096, and a Jellyfin admin name and password.
3. Finish the wizard, sign in, and make your first invite on the Invites tab.

## Before you install

jfa-go needs a Jellyfin (or Emby) server that it can reach. There is no default login: the setup wizard asks for your Jellyfin address and a Jellyfin admin account, and jfa-go then signs you in with that Jellyfin admin. Type addresses with your ZimaOS IP, like `http://[ZIMAOS-IP-ADDRESS]:8096`, not localhost, because localhost is the jfa-go app itself. When the wizard asks for jfa-go's own address, use `http://[ZIMAOS-IP-ADDRESS]:7538` so the invite links you send work. Every other setting, like email, Discord or Telegram, is on jfa-go's own Settings page and saved in `config.ini` in its data folder. The app starts in a few seconds.
