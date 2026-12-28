---
site: https://ferron.sh/
source: https://github.com/ferronweb/ferron
keywords: [web server, static site, reverse proxy, https, rust, nginx, Apache, Caddy]
---

# Ferron

Ferron is a fast web server written in Rust. Out of the box it serves the files in its web folder, so dropping an index.html there puts a website online. It also does reverse proxying, automatic HTTPS, caching, compression, rate limiting and PHP through FastCGI when you give it a configuration file.

## Features

- Static file serving with compression
- Reverse proxy and load balancing
- Automatic HTTPS with Let's Encrypt
- HTTP caching and rate limiting
- CGI, FastCGI and PHP support

## How to use

1. Open the www folder in the app's data folder with the Files app.
2. Copy your website's files into it, with an index.html.
3. Open http://[ZIMAOS-IP-ADDRESS]:8381.

## Before you install

Ferron serves whatever is in the www folder of its data folder. Until you add files there the page is empty.
