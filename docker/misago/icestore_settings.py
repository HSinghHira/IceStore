# IceStore settings for Misago: upstream's own project settings
# (devproject) with the debug parts turned off and everything that is kept
# put in /data. Values come from the start script (/data/secrets.env and
# the app's environment).
import os
from urllib.parse import urlsplit

from devproject.settings import *  # noqa: F401,F403

env = os.environ.get
DATA = "/data"
PUBLIC_URL = (env("PUBLIC_URL") or "http://localhost:7537").rstrip("/")

SECRET_KEY = env("SECRET_KEY") or ("build-only" if env("ICESTORE_BUILD") else None)
DEBUG = (env("MISAGO_DEBUG") or "false").lower() == "true"
ALLOWED_HOSTS = ["*"]
_url = urlsplit(PUBLIC_URL)
CSRF_TRUSTED_ORIGINS = [f"{_url.scheme}://{_url.netloc}"]
SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
USE_X_FORWARDED_HOST = True
CSRF_COOKIE_NAME = "misagocsrftoken"
SESSION_COOKIE_NAME = "misagosessionid"
CSRF_COOKIE_SECURE = SESSION_COOKIE_SECURE = _url.scheme == "https"

DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.postgresql",
        "NAME": "misago",
        "USER": "misago",
        "PASSWORD": env("DB_PASSWORD"),
        "HOST": "127.0.0.1",
        "PORT": 5432,
    }
}
_redis = f"redis://:{env('REDIS_PASSWORD') or ''}@127.0.0.1:6379"
CACHES = {
    "default": {
        "BACKEND": "django.core.cache.backends.redis.RedisCache",
        "LOCATION": f"{_redis}/1",
    }
}
SESSION_ENGINE = "django.contrib.sessions.backends.cache"
CELERY_BROKER_URL = f"{_redis}/0"
CELERY_BROKER_CONNECTION_RETRY_ON_STARTUP = True

LANGUAGE_CODE = env("LANGUAGE_CODE") or "en-us"
TIME_ZONE = env("TZ") or "UTC"

STATIC_ROOT = "/opt/misago/static"
MEDIA_ROOT = f"{DATA}/media"
MISAGO_USER_DATA_DOWNLOADS_WORKING_DIR = f"{DATA}/userdata"
MISAGO_AVATAR_GALLERY = "/opt/misago/devproject/avatargallery"
STATICFILES_STORAGE = "django.contrib.staticfiles.storage.ManifestStaticFilesStorage"

MIDDLEWARE = [m for m in MIDDLEWARE if not m.startswith("debug_toolbar")]  # noqa: F405
INSTALLED_PLUGINS = []
INSTALLED_APPS = [a for a in INSTALLED_APPS if a not in ("debug_toolbar",)]  # noqa: F405

# Mail: SMTP when EMAIL_HOST is set, otherwise printed to the app's log.
if env("EMAIL_HOST"):
    EMAIL_BACKEND = "django.core.mail.backends.smtp.EmailBackend"
    EMAIL_HOST = env("EMAIL_HOST")
    EMAIL_PORT = int(env("EMAIL_PORT") or 587)
    EMAIL_HOST_USER = env("EMAIL_HOST_USER") or ""
    EMAIL_HOST_PASSWORD = env("EMAIL_HOST_PASSWORD") or ""
    EMAIL_USE_TLS = (env("EMAIL_USE_TLS") or "true").lower() == "true"
    EMAIL_USE_SSL = (env("EMAIL_USE_SSL") or "false").lower() == "true"
else:
    EMAIL_BACKEND = "django.core.mail.backends.console.EmailBackend"
DEFAULT_FROM_EMAIL = env("DEFAULT_FROM_EMAIL") or "Forums <noreply@example.com>"

LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "handlers": {"console": {"class": "logging.StreamHandler"}},
    "root": {"handlers": ["console"], "level": env("LOG_LEVEL") or "WARNING"},
}
