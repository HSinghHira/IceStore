---
site: https://postiz.com
source: https://github.com/gitroomhq/postiz-app
screenshots: [Calendar]
keywords: [social media, scheduler, posts, marketing, X, LinkedIn, Buffer, Hootsuite]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DISABLE_REGISTRATION
    group: Accounts
    default: "false"
    description: >-
      Set to true to stop new sign-ups after the first account.
  - name: OPENAI_API_KEY
    group: AI
    default: ""
    description: >-
      OpenAI key for the AI writing helper.
  - name: X_API_KEY
    group: Social networks
    default: ""
    description: >-
      X (Twitter) app key.
  - name: X_API_SECRET
    group: Social networks
    default: ""
    description: >-
      X (Twitter) app secret.
  - name: LINKEDIN_CLIENT_ID
    group: Social networks
    default: ""
    description: >-
      LinkedIn app client ID.
  - name: LINKEDIN_CLIENT_SECRET
    group: Social networks
    default: ""
    description: >-
      LinkedIn app client secret.
  - name: REDDIT_CLIENT_ID
    group: Social networks
    default: ""
    description: >-
      Reddit app client ID.
  - name: REDDIT_CLIENT_SECRET
    group: Social networks
    default: ""
    description: >-
      Reddit app client secret.
  - name: FACEBOOK_APP_ID
    group: Social networks
    default: ""
    description: >-
      Facebook and Instagram app ID.
  - name: FACEBOOK_APP_SECRET
    group: Social networks
    default: ""
    description: >-
      Facebook and Instagram app secret.
  - name: THREADS_APP_ID
    group: Social networks
    default: ""
    description: >-
      Threads app ID.
  - name: THREADS_APP_SECRET
    group: Social networks
    default: ""
    description: >-
      Threads app secret.
  - name: YOUTUBE_CLIENT_ID
    group: Social networks
    default: ""
    description: >-
      YouTube (Google) client ID.
  - name: YOUTUBE_CLIENT_SECRET
    group: Social networks
    default: ""
    description: >-
      YouTube (Google) client secret.
  - name: TIKTOK_CLIENT_ID
    group: Social networks
    default: ""
    description: >-
      TikTok client key.
  - name: TIKTOK_CLIENT_SECRET
    group: Social networks
    default: ""
    description: >-
      TikTok client secret.
  - name: PINTEREST_CLIENT_ID
    group: Social networks
    default: ""
    description: >-
      Pinterest app ID.
  - name: PINTEREST_CLIENT_SECRET
    group: Social networks
    default: ""
    description: >-
      Pinterest app secret.
  - name: DISCORD_CLIENT_ID
    group: Social networks
    default: ""
    description: >-
      Discord app client ID.
  - name: DISCORD_CLIENT_SECRET
    group: Social networks
    default: ""
    description: >-
      Discord app client secret.
  - name: DISCORD_BOT_TOKEN_ID
    group: Social networks
    default: ""
    description: >-
      Discord bot token.
  - name: SLACK_ID
    group: Social networks
    default: ""
    description: >-
      Slack app client ID.
  - name: SLACK_SECRET
    group: Social networks
    default: ""
    description: >-
      Slack app client secret.
  - name: SLACK_SIGNING_SECRET
    group: Social networks
    default: ""
    description: >-
      Slack signing secret.
  - name: MASTODON_URL
    group: Social networks
    default: "https://mastodon.social"
    description: >-
      Your Mastodon server.
  - name: MASTODON_CLIENT_ID
    group: Social networks
    default: ""
    description: >-
      Mastodon app client ID.
  - name: MASTODON_CLIENT_SECRET
    group: Social networks
    default: ""
    description: >-
      Mastodon app client secret.
  - name: GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub app client ID for signing in with GitHub.
  - name: GITHUB_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub app client secret.
  - name: EMAIL_PROVIDER
    group: Email
    default: ""
    description: >-
      Email sender for activation and reset emails: resend or nodemailer.
  - name: EMAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server (nodemailer).
  - name: EMAIL_PORT
    group: Email
    default: ""
    description: >-
      SMTP port.
  - name: EMAIL_SECURE
    group: Email
    default: ""
    description: >-
      Set to true for SMTP over TLS.
  - name: EMAIL_USER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: EMAIL_PASS
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: EMAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Address emails come from.
  - name: EMAIL_FROM_NAME
    group: Email
    default: ""
    description: >-
      Name emails come from.
---

# Postiz

Postiz is a social media scheduler, like Buffer or Hootsuite. Write a post once, pick the networks and the time, and Postiz publishes it for you. It works with X, LinkedIn, Bluesky, Mastodon, Reddit, Instagram, YouTube, TikTok, Discord and more. PostgreSQL, Redis and the Temporal job engine run inside the app.

## Features

- Calendar to plan and schedule posts
- Over 20 social networks, including X, LinkedIn, Bluesky and Mastodon
- Teams, comments and approvals
- Analytics for your posts
- AI helper for writing posts (with your own OpenAI key)

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open Postiz and make your account.
3. Add a channel for each social network you use, then write your first post.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7796`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. Each social network needs its own developer app keys; several networks (like LinkedIn and Instagram) only accept an https address, so for those put Postiz behind a domain with HTTPS and set `PUBLIC_URL` to it.
