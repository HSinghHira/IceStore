---
name: Tailscale HTTPS Manager
site: https://github.com/billyj80/tailscale-https-manager
source: https://github.com/billyj80/tailscale-https-manager
keywords: [tailscale, https, certificates, tailnet, reverse proxy]
services:
  - { name: Dashboard, path: /, icon: globe }
variables:
  - name: SESSION_SECRET
    group: Security
    default: ""
    description: >-
      The secret that keeps you signed in. It is made on first start and saved
      as .session_secret in the data folder. Only set it if you want your own
      (at least 32 characters). Changing it signs everyone out.
  - name: COOKIE_SECURE
    group: Security
    default: "false"
    description: >-
      Set to true only when you open the app through HTTPS (a reverse proxy).
      With true, sign-in won't work over plain http.
  - name: PORT_MIN
    group: Routes
    default: "8443"
    description: >-
      The lowest HTTPS port a route may use. Funnel only works on 443, 8443
      and 10000, so lower this to 443 if you want a public route there.
  - name: PORT_MAX
    group: Routes
    default: "8999"
    description: >-
      The highest HTTPS port a route may use. Raise it to 10000 or more to
      allow Funnel on port 10000.
---

# Tailscale HTTPS Manager

A small, password-protected web page for managing `tailscale serve` HTTPS routes on the Tailscale container you already run. Pick an app and a port, and it is reachable at `https://your-device.your-tailnet.ts.net:PORT` with a real certificate, on your tailnet only or, with Funnel, on the internet.

## Features

- Lists every Tailscale Serve HTTPS route, including ones you made by hand (it never changes or removes those)
- Add, turn off, turn on and remove routes, picking apps and their ports from a list of your Docker containers
- Make a route public on the internet with Tailscale Funnel, or keep it on your tailnet only, with a Public badge on public routes
- Choose which Tailscale container to manage from Settings; each one keeps its own route list
- Funnel status check: HTTPS certificates, Funnel permission and usable ports
- Two-factor sign-in with an authenticator app, plus eight recovery codes, and a block after repeated failed sign-ins

## How to use

1. Install and sign in to the Tailscale app first. It must use host networking, which IceStore's Tailscale app does.
2. Open the app from your dashboard, or go to `http://[ZIMAOS-IP-ADDRESS]:7292`.
3. Sign in as `admin` (or your `MANAGER_USER`). The password is in `/DATA/AppData/tailscale-https-manager/data/password.txt` (open it with the Files app) and in the app log, unless you typed your own in `MANAGER_PASSWORD`.
4. Click **Add**, pick the app and its port on your ZimaOS box (the host port, not the one inside the container), and an HTTPS port from 8443 to 8999.
5. Open the new route with its **Open** link from any device on your tailnet.
6. Turn on two-factor sign-in in Settings (the gear button).

## Before you install

Install and sign in the Tailscale app first, and turn on HTTPS certificates in your Tailscale admin console. The app manages the Docker container named in `TAILSCALE_CONTAINER` (`tailscale`, the name IceStore's Tailscale app uses); you can pick another one later in Settings. Leave `MANAGER_PASSWORD` blank and the app makes its own random password on first start, saved in `password.txt` in the app's `data` folder and shown in the app log; the session secret is made for you too. The app mounts Docker's socket, which is full control of Docker on your box: use it on your home network only and never open port 7292 to the internet or through Funnel. For Funnel, the device needs the `funnel` attribute in your Tailscale access policy, and Funnel only works on HTTPS ports 443, 8443 and 10000. It runs on amd64 (Intel/AMD) only, because upstream publishes no arm64 image. Four more settings are in the Variables tab and are added in the app settings.
