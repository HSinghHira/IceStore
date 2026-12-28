---
site: https://www.domjudge.org
source: https://github.com/DOMjudge/domjudge
screenshots: [Scoreboard, Team overview, Problem set]
keywords: [programming contest, ICPC, online judge, competitive programming, scoreboard, Kattis, education]
variables:
  - name: DJ_DB_INSTALL_BARE
    group: Setup
    default: "0"
    description: >-
      1 makes the first database without the example contest and problems.
  - name: FPM_MAX_CHILDREN
    group: Performance
    default: "40"
    description: >-
      Most PHP processes at once.
  - name: FPM_MEMORY_LIMIT
    group: Performance
    default: "2G"
    description: >-
      Memory limit of each PHP process.
  - name: TRUSTED_PROXIES
    group: Network
    default: ""
    description: >-
      Addresses of reverse proxies in front of DOMjudge, comma separated.
---

# DOMjudge

DOMjudge runs programming contests. Teams submit solutions in C, C++, Java, Python, Kotlin and more, a judgehost compiles and runs them in a sandbox against your test data, and the live scoreboard shows the standings. The jury manages problems, teams, clarifications and rejudging in the web interface. It is the system used at the ICPC World Finals. This app runs the domserver (with MariaDB inside) and one judgehost next to it.

## Features

- Web interface for jury, teams and the public scoreboard
- Judgehost that compiles and runs submissions in a sandbox
- Many languages, custom validators and interactive problems
- Clarifications, balloons and rejudging
- Import problems in the Kattis/ICPC problem package format
- REST API compatible with the CCS specification

## How to use

1. Open DOMjudge and sign in as admin with the password from the app's log or the data folder.
2. Add a contest, problems with test data, and teams.
3. Teams sign in and submit; the judgehost judges them and the scoreboard updates.

## Before you install

Sign in as admin. The first password is made on the first start, shown in the app's log and saved in /DATA/AppData/domjudge/data/etc/initial_admin_password.secret (open it with the Files app). The judgehost runs privileged with access to the host's cgroups, as DOMjudge needs to limit each submission's time and memory.
