# IceStore: makes the admin account on first start and keeps the forum's
# address setting (used in emails) in step with PUBLIC_URL on every start.
import os

import django

django.setup()

from misago.conf.models import Setting  # noqa: E402
from misago.conf.cache import clear_settings_cache  # noqa: E402
from misago.users.models import User  # noqa: E402

address = os.environ["PUBLIC_URL"].rstrip("/") + "/"
Setting.objects.change_setting("forum_address", address)
clear_settings_cache()

if not User.objects.filter(is_superuser=True).exists():
    from django.core.management import call_command

    call_command(
        "createsuperuser",
        username=os.environ.get("ADMIN_USERNAME") or "admin",
        email=os.environ.get("ADMIN_EMAIL") or "admin@example.com",
        password=os.environ["ADMIN_PASSWORD"],
        interactive=False,
    )
    print("created the admin account")
