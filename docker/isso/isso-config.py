"""Write Isso's config file from environment variables (IceStore).

Usage: isso-config.py <config dir>

Every start, the keys in SETTINGS are set from their variable. A blank or
missing variable means Isso's default: the key is removed again if this
script wrote it on an earlier start (the names are kept in
.icestore-applied), and a key someone wrote by hand is left alone.
"""
import configparser
import os
import secrets
import sys

conf_dir = sys.argv[1]
cfg_path = os.path.join(conf_dir, "isso.cfg")
secrets_path = os.path.join(conf_dir, ".icestore-secrets")
applied_path = os.path.join(conf_dir, ".icestore-applied")

# variable -> (section, key)
SETTINGS = {
    "ISSO_HOST": ("general", "host"),
    "ISSO_NAME": ("general", "name"),
    "ISSO_MAX_AGE": ("general", "max-age"),
    "ISSO_NOTIFY": ("general", "notify"),
    "ISSO_REPLY_NOTIFICATIONS": ("general", "reply-notifications"),
    "ISSO_GRAVATAR": ("general", "gravatar"),
    "ISSO_LATEST_ENABLED": ("general", "latest-enabled"),
    "ISSO_ADMIN_PASSWORD": ("admin", "password"),
    "ISSO_MODERATION": ("moderation", "enabled"),
    "ISSO_MODERATION_APPROVE_KNOWN": ("moderation", "approve-if-email-previously-approved"),
    "ISSO_MODERATION_PURGE_AFTER": ("moderation", "purge-after"),
    "ISSO_PUBLIC_ENDPOINT": ("server", "public-endpoint"),
    "ISSO_TRUSTED_PROXIES": ("server", "trusted-proxies"),
    "ISSO_SAMESITE": ("server", "samesite"),
    "ISSO_SMTP_HOST": ("smtp", "host"),
    "ISSO_SMTP_PORT": ("smtp", "port"),
    "ISSO_SMTP_SECURITY": ("smtp", "security"),
    "ISSO_SMTP_USERNAME": ("smtp", "username"),
    "ISSO_SMTP_PASSWORD": ("smtp", "password"),
    "ISSO_SMTP_TO": ("smtp", "to"),
    "ISSO_SMTP_FROM": ("smtp", "from"),
    "ISSO_GUARD_ENABLED": ("guard", "enabled"),
    "ISSO_GUARD_RATELIMIT": ("guard", "ratelimit"),
    "ISSO_GUARD_REQUIRE_AUTHOR": ("guard", "require-author"),
    "ISSO_GUARD_REQUIRE_EMAIL": ("guard", "require-email"),
    "ISSO_GUARD_REPLY_TO_SELF": ("guard", "reply-to-self"),
    "ISSO_RSS_BASE": ("rss", "base"),
}

# ---- per-install secrets, made once ----
saved = {}
if os.path.exists(secrets_path):
    with open(secrets_path) as f:
        for line in f:
            if "=" in line:
                k, v = line.rstrip("\n").split("=", 1)
                saved[k] = v
changed = False
for name in ("ADMIN_PASSWORD", "HASH_SALT"):
    if not saved.get(name):
        saved[name] = secrets.token_hex(12)
        changed = True
        print(f"[icestore] first start: made {name} in {secrets_path}")
if changed:
    old = os.umask(0o077)
    with open(secrets_path + ".tmp", "w") as f:
        f.writelines(f"{k}={v}\n" for k, v in saved.items())
    os.replace(secrets_path + ".tmp", secrets_path)
    os.umask(old)

cfg = configparser.ConfigParser(interpolation=None)
cfg.optionxform = str
if os.path.exists(cfg_path):
    cfg.read(cfg_path)

def put(section, key, value):
    if not cfg.has_section(section):
        cfg.add_section(section)
    cfg.set(section, key, value)

# Fixed by IceStore: the database in the /db volume, the admin page on, and
# this install's own hash salt.
put("general", "dbpath", "/db/comments.db")
put("admin", "enabled", "true")
if not cfg.has_option("admin", "password"):
    put("admin", "password", saved["ADMIN_PASSWORD"])
if not cfg.has_option("hash", "salt"):
    put("hash", "salt", saved["HASH_SALT"])

applied_before = set()
if os.path.exists(applied_path):
    with open(applied_path) as f:
        applied_before = {line.strip() for line in f if line.strip()}
applied_now = set()

for var, (section, key) in SETTINGS.items():
    value = os.environ.get(var, "").strip()
    if var == "ISSO_HOST" and value.upper() == "CHANGEME":
        print("[icestore] ISSO_HOST is still CHANGEME: set it to your site's address "
              "(like https://blog.example.com) in the app settings.")
        value = ""
    if value:
        if var == "ISSO_HOST":
            # several sites: one per line, as Isso expects
            value = "\n" + "\n".join(v.strip() for v in value.replace(",", " ").split() if v.strip())
        put(section, key, value)
        applied_now.add(var)
    elif var in applied_before and cfg.has_option(section, key):
        cfg.remove_option(section, key)
        if var == "ISSO_ADMIN_PASSWORD":
            put("admin", "password", saved["ADMIN_PASSWORD"])

with open(cfg_path + ".tmp", "w") as f:
    cfg.write(f)
os.replace(cfg_path + ".tmp", cfg_path)
with open(applied_path, "w") as f:
    f.writelines(f"{v}\n" for v in sorted(applied_now))
