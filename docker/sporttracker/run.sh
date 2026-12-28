#!/bin/bash
# Starts SportTracker and copies the admin password it prints once (on the
# first start) to /data/admin-password.txt, so it can be read later.
cd /opt/SportTracker/sporttracker
/opt/SportTracker/myvenv/bin/python /opt/SportTracker/sporttracker/SportTracker.py 2>&1 | while IFS= read -r line; do
  printf '%s\n' "$line"
  case "$line" in
    *"Created default admin user with password"*)
      pw=${line#*password: \"}
      pw=${pw%%\"*}
      printf 'user: admin\npassword: %s\n' "$pw" > /data/admin-password.txt
      ;;
  esac
done
