
# ---- IceStore: more settings from env vars ----
# Added to upstream's deploy/docker/local_settings.py. A missing or blank
# variable keeps MediaCMS's own default (cms/settings.py).
def _icestore_bool(value):
    return value.strip().lower() in ("1", "true", "yes", "on")


for _name in ("REGISTER_ALLOWED", "USERS_CAN_SELF_REGISTER", "GLOBAL_LOGIN_REQUIRED",
              "USERS_NEEDS_TO_BE_APPROVED", "CAN_LIKE_MEDIA", "ALLOW_ANONYMOUS_USER_LISTING",
              "EMAIL_USE_TLS"):
    if os.getenv(_name, "").strip():
        globals()[_name] = _icestore_bool(os.environ[_name])

for _name in ("PORTAL_DESCRIPTION", "CAN_ADD_MEDIA", "CAN_COMMENT", "PORTAL_WORKFLOW",
              "DEFAULT_FROM_EMAIL", "EMAIL_HOST", "EMAIL_HOST_USER", "EMAIL_HOST_PASSWORD",
              "TIME_ZONE"):
    if os.getenv(_name, "").strip():
        globals()[_name] = os.environ[_name].strip()

if os.getenv("DEFAULT_FROM_EMAIL", "").strip():
    SERVER_EMAIL = DEFAULT_FROM_EMAIL
if os.getenv("EMAIL_PORT", "").strip():
    EMAIL_PORT = int(os.environ["EMAIL_PORT"])
if os.getenv("ADMIN_EMAIL_LIST", "").strip():
    ADMIN_EMAIL_LIST = [e.strip() for e in os.environ["ADMIN_EMAIL_LIST"].split(",") if e.strip()]
if os.getenv("UPLOAD_MAX_SIZE_MB", "").strip():
    UPLOAD_MAX_SIZE = int(os.environ["UPLOAD_MAX_SIZE_MB"]) * 1024 * 1024

# Forms sent from the address people open MediaCMS at (also https through a
# reverse proxy) pass Django's CSRF check.
CSRF_TRUSTED_ORIGINS = [FRONTEND_HOST.rstrip("/")]
