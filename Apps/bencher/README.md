---
site: https://bencher.dev
source: https://github.com/bencherdev/bencher
keywords: [benchmarking, performance, CI, regression testing, continuous benchmarking, developer tools, Codspeed]
---

# Bencher

Bencher tracks your benchmark results over time and warns you when code gets slower. Run the bencher CLI in CI with any benchmark tool (Rust, Go, C++, Python, Java, JavaScript and more), and Bencher stores each result per branch and test bed, draws the history in charts, and fails the pull request when a result crosses a threshold. This app runs the API with its SQLite database and the web Console from Bencher's own images.

## Features

- Works with most benchmark harnesses and languages
- Statistical thresholds that catch regressions
- Per-branch and per-testbed history with charts
- Fails pull requests and comments with results in CI
- Organizations, projects and API tokens
- SQLite database kept in the data folder

## How to use

1. Open the app and sign up with your email.
2. Find the six-digit code in the bencher-api container log (no email server is set up), and type it on the page.
3. Create a project and an API token, then run bencher run --host http://[ZIMAOS-IP-ADDRESS]:8458 in your CI job.

## Before you install

Bencher has two ports. Open the Console on port 8457 in your browser. The bencher CLI and CI jobs talk to the API on port 8458, so use --host http://[ZIMAOS-IP-ADDRESS]:8458 there (replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address). No email server is set up, so sign-up and sign-in codes are written to the log. Open the bencher-api container log in ZimaOS to read them. The API writes its settings, with its own secret key, to the config folder on the first start. To send real emails or change the sign-in link address, edit bencher.json there.
