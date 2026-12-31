"""Makes new SQLite files writable for the bot and the dashboard alike.

They are two users here (both root in upstream's containers) that share
savedata/ through a group. SQLite creates its files as 0644 whatever the umask
allows, so a database made by one could not be written by the other: the
dashboard makes the one of every bot added on the home page. Python loads this
file by itself, in the bot and the dashboard only (PYTHONPATH in doppler-svc).
"""
import os
import sqlite3
import sqlite3.dbapi2

_connect = sqlite3.connect


def connect(database, *args, **kwargs):
    if not kwargs.get("uri") and isinstance(database, (str, os.PathLike)) \
            and str(database) not in ("", ":memory:"):
        try:
            # Only a file that is not there yet. Opening and closing one that is
            # would drop this process's locks on it.
            os.close(os.open(database, os.O_CREAT | os.O_EXCL | os.O_RDWR, 0o660))
        except OSError:
            pass  # it exists, or SQLite will say what is wrong
    return _connect(database, *args, **kwargs)


sqlite3.connect = sqlite3.dbapi2.connect = connect
