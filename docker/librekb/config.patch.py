"""Makes LibreKB's config.php from upstream's config.example.php, with every
setting read from the environment (filled in by icestore-init).

Upstream's example sets the values in its constructor; this replaces the
database, system and email assignments with getenv() calls and fails the
build if one of them is no longer there."""
import re
import sys

src, dst = sys.argv[1], sys.argv[2]
s = open(src).read()

ENV = {
    "db_host": ("LIBREKB_DB_HOST", "'127.0.0.1'"),
    "db_user": ("LIBREKB_DB_USER", "'librekb'"),
    "db_pass": ("LIBREKB_DB_PASS", "''"),
    "db_name": ("LIBREKB_DB_NAME", "'librekb'"),
    "systemURL": ("LIBREKB_SYSTEM_URL", "'http://localhost/'"),
    "mailHost": ("MAIL_HOST", "''"),
    "mailUsername": ("MAIL_USERNAME", "''"),
    "mailPassword": ("MAIL_PASSWORD", "''"),
    "mailSMTPSecure": ("MAIL_ENCRYPTION", "'tls'"),
    "mailFrom": ("MAIL_FROM", "''"),
}

# Replace the Docker/standard if-else block with one set of assignments.
start = s.index("if (file_exists('/.dockerenv'))")
end = s.index("/* Email Configuration */")
block = "".join(
    f"        $this->{k} = getenv('{e}') !== false ? getenv('{e}') : {d};\n"
    for k, (e, d) in ENV.items() if k in ("db_host", "db_user", "db_pass", "db_name", "systemURL")
)
block += "        $this->bypassRequirements = true;\n\n        "
s = s[:start] + block + s[end:]

for k in ("mailHost", "mailUsername", "mailPassword", "mailSMTPSecure", "mailFrom"):
    e, d = ENV[k]
    s, n = re.subn(rf"\$this->{k}\s*=\s*'[^']*';", f"$this->{k} = getenv('{e}') !== false ? getenv('{e}') : {d};", s)
    assert n == 1, k
s, n = re.subn(r"\$this->mailPort\s*=\s*\d+;", "$this->mailPort = (int)(getenv('MAIL_PORT') ?: 587);", s)
assert n == 1, "mailPort"
s, n = re.subn(r"\$this->mailSMTPAuth\s*=\s*true;", "$this->mailSMTPAuth = getenv('MAIL_USERNAME') !== false && getenv('MAIL_USERNAME') !== '';", s)
assert n == 1, "mailSMTPAuth"
open(dst, "w").write(s)
