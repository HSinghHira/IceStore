---
screenshots: [Flow builder, Run details, AI agents]
site: https://www.activepieces.com
keywords: [automation, workflows, integrations, no-code, ai agents, mcp, Zapier, Make, n8n, IFTTT]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: AP_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com. Needed for invites, password
      resets and flow alerts by email.
  - name: AP_SMTP_PORT
    group: Email
    default: ""
    description: >-
      Your mail server's port, usually 587 or 465.
  - name: AP_SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: AP_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: AP_SMTP_SENDER_EMAIL
    group: Email
    default: ""
    description: >-
      The address emails are sent from.
  - name: AP_SMTP_SENDER_NAME
    group: Email
    default: ""
    description: >-
      The name shown on emails Activepieces sends.
  - name: AP_GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client ID for a "Sign in with Google" button. Set it
      together with AP_GOOGLE_CLIENT_SECRET.
  - name: AP_GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client secret, set together with AP_GOOGLE_CLIENT_ID.
  - name: AP_CLOUD_AUTH_ENABLED
    group: Sign-in
    default: "true"
    description: >-
      Set to false to stop using Activepieces' hosted OAuth apps when you
      connect pieces like Gmail; then you bring your own OAuth apps.
  - name: AP_FLOW_TIMEOUT_SECONDS
    group: Flows
    default: "600"
    description: >-
      The longest one flow run may take, in seconds. Stopping or updating
      the app waits up to 705 seconds (600 plus 105) for running flows, so
      a flow that runs longer than 600 seconds can be cut off on a stop.
  - name: AP_TRIGGER_DEFAULT_POLL_INTERVAL
    group: Flows
    default: "5"
    description: >-
      Minutes between checks for new data on polling triggers, like new
      rows in a sheet.
  - name: AP_TRIGGER_TIMEOUT_SECONDS
    group: Flows
    default: "60"
    description: >-
      The longest one trigger check may take, in seconds.
  - name: AP_WEBHOOK_TIMEOUT_SECONDS
    group: Flows
    default: "30"
    description: >-
      How long a webhook that waits for its flow's answer may wait, in
      seconds (15 minutes at most).
  - name: AP_WORKER_CONCURRENCY
    group: Flows
    default: "1"
    description: >-
      How many flow runs happen at the same time. Raise it if runs queue up
      and you have memory to spare.
  - name: AP_DEFAULT_CONCURRENT_JOBS_LIMIT
    group: Flows
    default: "5"
    description: >-
      Most runs one project may have going at once.
  - name: AP_ENABLE_FLOW_ON_PUBLISH
    group: Flows
    default: "true"
    description: >-
      Set to false so publishing a new flow version does not turn the flow
      on by itself.
  - name: AP_EXECUTION_MODE
    group: Flows
    default: UNSANDBOXED
    description: >-
      How code steps are isolated: UNSANDBOXED, SANDBOX_CODE_ONLY,
      SANDBOX_PROCESS or SANDBOX_CODE_AND_PROCESS. With the default, code
      steps run inside the app's container and can read its data, so only
      let people you trust build flows. Read upstream's sandboxing page
      before changing it; some modes need a privileged container.
  - name: AP_NETWORK_MODE
    group: Flows
    default: ""
    description: >-
      Set to STRICT to stop code steps and pieces from reaching private,
      local and cloud-metadata addresses.
  - name: AP_SSRF_ALLOW_LIST
    group: Flows
    default: ""
    description: >-
      Addresses or ranges that STRICT mode still allows, separated by commas,
      like 192.168.1.50,10.0.0.0/24.
  - name: AP_EXECUTION_DATA_RETENTION_DAYS
    group: Storage
    default: "30"
    description: >-
      Days to keep run history and logs. Keep it bigger than
      AP_PAUSED_FLOW_TIMEOUT_DAYS.
  - name: AP_PAUSED_FLOW_TIMEOUT_DAYS
    group: Storage
    default: "30"
    description: >-
      The longest a paused flow (waiting for an approval or a delay) may
      wait, in days. Upstream uses 30 for both this and
      AP_EXECUTION_DATA_RETENTION_DAYS; to keep the history of long-paused
      runs, set the retention at least one day bigger.
  - name: AP_MAX_FILE_SIZE_MB
    group: Storage
    default: "25"
    description: >-
      Largest file a step or trigger may upload, in MB.
  - name: AP_MAX_WEBHOOK_PAYLOAD_SIZE_MB
    group: Storage
    default: "25"
    description: >-
      Largest webhook body Activepieces accepts, in MB.
  - name: AP_MAX_FLOW_RUN_LOG_SIZE_MB
    group: Storage
    default: "50"
    description: >-
      Largest total size of all step inputs and outputs in one run, in MB.
  - name: AP_MAX_RECORDS_PER_TABLE
    group: Storage
    default: "10000"
    description: >-
      Most rows one Activepieces table may hold.
  - name: AP_PIECES_SYNC_MODE
    group: Pieces
    default: OFFICIAL_AUTO
    description: >-
      OFFICIAL_AUTO keeps the list of pieces up to date from Activepieces'
      cloud; NONE turns that off.
  - name: AP_USE_CDN_FOR_BUNDLES
    group: Pieces
    default: "false"
    description: >-
      Set to true to download pieces from Activepieces' CDN first instead of
      the npm registry.
  - name: AP_TELEMETRY_ENABLED
    group: Privacy
    default: "true"
    description: >-
      Set to false before the first start to turn off product analytics.
      Later, change it under Platform Admin, Account, Configurations.
  - name: AP_MCP_URL
    group: Server
    default: ""
    description: >-
      A separate public address for MCP, like https://mcp.example.com. It
      must not share a host name with AP_FRONTEND_URL.
  - name: AP_ENCRYPTION_KEY
    group: Server
    default: ""
    description: >-
      Leave it out. Activepieces makes a key on first start and keeps it in
      settings.json in the data folder. Never change it afterwards, or saved
      connections can't be read.
  - name: AP_JWT_SECRET
    group: Server
    default: ""
    description: >-
      Leave it out. The app makes one on first start and keeps it in
      .icestore-jwt-secret in the data folder. A value set here is used and
      saved there. Changing it signs everyone out.
  - name: AP_LOG_LEVEL
    group: Logs
    default: info
    description: >-
      How much Activepieces logs: error, warn, info or debug.
---

# Activepieces

Activepieces is an open source automation tool, like Zapier, that you run yourself. Build flows that start on a schedule, a webhook or an event in another app, then pass data through hundreds of integrations, code steps, branches, loops and AI agents. This is upstream's single-container setup, with the database and job queue inside.

## Features

- Drag-and-drop flow builder with branches, loops and approvals
- Hundreds of pieces (integrations) such as Gmail, Slack, Google Sheets, Notion, OpenAI and webhooks
- Code steps in TypeScript with any npm package
- AI agents and an MCP server, so AI tools can use your pieces
- Tables, forms and human-in-the-loop steps
- Run history with the input and output of every step

## How to use

1. Open Activepieces from your dashboard.
2. Sign up right away. The first account becomes the admin.
3. Make a flow: pick a trigger, add steps and publish it.
4. For webhooks from other devices, change `localhost` in `AP_FRONTEND_URL` to your ZimaOS IP.

## Before you install

Activepieces needs about 2 GB of memory. It works from any device with `AP_FRONTEND_URL` left at `http://localhost:7261`, but webhook links are built from it, so change `localhost` to your ZimaOS IP (like `http://192.168.1.20:7261`), or to your public https address when outside services must reach your webhooks. There is no default login: open `http://[ZIMAOS-IP-ADDRESS]:7261` right after install and sign up straight away, because whoever signs up first becomes the admin. Code steps run inside the container, so only let people you trust build flows. Over plain http, passwords cross your network unencrypted; to use it from the internet, put a reverse proxy with https in front and don't forward port 7261 itself on your router. Activepieces makes its own encryption key on first start and keeps it, with the embedded database, in `/DATA/AppData/activepieces/data`. Back that folder up. This setup runs on one machine only and can't move to Activepieces Enterprise. More settings (email, flow limits, run history) are in the Variables tab; add them in the app settings. The first start takes about 2 minutes.
