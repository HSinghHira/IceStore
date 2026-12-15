# Gives wger's built-in admin account (upstream's fixture: admin /
# adminadmin) the per-install password. Run with manage.py shell.
#
#   ICESTORE_FORCE=1  always set it (a password typed in the app settings)
#   otherwise         only while the account still has upstream's password
#
# Prints one of: set, kept, missing.
import os

from django.contrib.auth.models import User

password = os.environ['ICESTORE_ADMIN_PASSWORD']
force = os.environ.get('ICESTORE_FORCE') == '1'
user = User.objects.filter(username='admin').first()
if user is None:
    print('missing')
elif force or user.check_password('adminadmin'):
    if not user.check_password(password):
        user.set_password(password)
        user.save(update_fields=['password'])
    print('set')
else:
    print('kept')
