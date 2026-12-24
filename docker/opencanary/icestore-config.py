"""Write OpenCanary's config for IceStore.

Usage: icestore-config.py <person's config> <log file> <runtime config>

First start: the person's config is made from upstream's sample settings with
the FTP, HTTP, SSH and Telnet decoys on and a log file in the data folder.
Every start: that file is read (never changed again) and written to the
runtime path with the app's variables added. A variable left blank keeps
what the file says.
"""

import json
import os
import sys
from importlib.resources import files


def log(msg):
    print("[icestore] " + msg, flush=True)


def env(name):
    return (os.environ.get(name) or "").strip()


def first_config(log_file):
    with open(files("opencanary").joinpath("data", "settings.json")) as f:
        conf = json.load(f)
    conf["device.node_id"] = "zimaos-canary"
    for service in ("ftp", "http", "ssh", "telnet"):
        conf[service + ".enabled"] = True
    conf["http.skin"] = "nasLogin"
    conf["logger"]["kwargs"]["handlers"]["file"]["filename"] = log_file
    return conf


def main():
    user_path, log_file, runtime_path = sys.argv[1:4]

    if not os.path.exists(user_path):
        conf = first_config(log_file)
        tmp = user_path + ".tmp"
        with open(tmp, "w") as f:
            json.dump(conf, f, indent=4)
            f.write("\n")
        os.replace(tmp, user_path)
        log("first start: wrote opencanary.conf in the data folder "
            "(FTP, HTTP, SSH and Telnet decoys on). Edit it to change decoys.")

    try:
        with open(user_path) as f:
            conf = json.load(f)
    except ValueError as e:
        log("opencanary.conf in the data folder is not valid JSON (%s). "
            "Fix it, or delete it to get a fresh one on the next start." % e)
        return 1

    if env("OPENCANARY_NODE_ID"):
        conf["device.node_id"] = env("OPENCANARY_NODE_ID")

    ignore = [ip.strip() for ip in env("OPENCANARY_IGNORE_IPS").split(",") if ip.strip()]
    if ignore:
        conf["ip.ignorelist"] = sorted(set(conf.get("ip.ignorelist", [])) | set(ignore))

    handlers = conf.setdefault("logger", {}).setdefault("kwargs", {}).setdefault("handlers", {})
    alerts = []
    if env("OPENCANARY_WEBHOOK_URL"):
        # Any URL that takes a JSON POST: {"message": "<event as JSON>"}.
        handlers["icestore-webhook"] = {
            "class": "opencanary.logger.WebhookHandler",
            "url": env("OPENCANARY_WEBHOOK_URL"),
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "data": {"message": "%(message)s"},
            "status_code": 200,
            # No alert for opencanaryd's own start-up messages (logtype 1001).
            "ignore": ['"logtype": 1001'],
        }
        alerts.append("webhook")
    if env("OPENCANARY_SLACK_WEBHOOK_URL"):
        handlers["icestore-slack"] = {
            "class": "opencanary.logger.SlackHandler",
            "webhook_url": env("OPENCANARY_SLACK_WEBHOOK_URL"),
        }
        alerts.append("Slack")
    if env("OPENCANARY_TEAMS_WEBHOOK_URL"):
        handlers["icestore-teams"] = {
            "class": "opencanary.logger.TeamsHandler",
            "webhook_url": env("OPENCANARY_TEAMS_WEBHOOK_URL"),
        }
        alerts.append("Teams")

    tmp = runtime_path + ".tmp"
    with open(tmp, "w") as f:
        json.dump(conf, f, indent=4)
    os.replace(tmp, runtime_path)

    on = sorted(k[: -len(".enabled")] for k, v in conf.items()
                if k.endswith(".enabled") and v is True and k.count(".") == 1)
    log("decoys on: " + (", ".join(on) or "none"))
    log("alerts: " + (", ".join(alerts) if alerts else "log only (set a webhook in the app settings)"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
