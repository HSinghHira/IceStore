---
site: https://diskoverdata.com/
source: https://github.com/linuxserver/docker-diskover
screenshots: [Dashboard, Search]
keywords: [disk usage, storage analyzer, file search, windirstat, treesize, duplicates, elasticsearch, storage]
variables:
  - name: ES_HEAP
    group: Elasticsearch
    default: "512m"
    description: >-
      Memory for Elasticsearch, like 1g for very large disks.
---

# diskover

diskover scans your folders into a search index and shows what takes up space: the biggest folders and files, old files, duplicates by name, file types and who owns what. Search across millions of files in a second. This app runs diskover with its Elasticsearch inside, so it is one app with one folder, and it can read your ZimaOS /DATA folder.

## Features

- Find the biggest folders and files fast
- Search every file by name, type, size or date
- Charts of space by file type, age and owner
- Scheduled scans with cron
- Elasticsearch built in

## How to use

1. Install the app and wait a minute for Elasticsearch to start.
2. Make the first scan: open a terminal and run docker exec -u abc -d diskover python3 /app/diskover/diskover.py -i diskover-data /data
3. Open diskover, sign in with diskover / darkdata and pick a new password.
4. For scans on a schedule, edit the crontab in /DATA/AppData/diskover/config and restart the app.

## Before you install

Sign in with diskover and darkdata. diskover asks you for a new password on that first login. The pages stay empty until the first scan. Start one in a terminal: docker exec -u abc -d diskover python3 /app/diskover/diskover.py -i diskover-data /data diskover can read all of /DATA but does not change anything there.
