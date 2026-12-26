
## ---- added by IceStore ----
## More SMTP settings from the environment (upstream's config.php only
## reads MAILHOST), each only when it is set, then /data/config-extra.php
## for any other phpList setting (see phpList's config_extended.php).
if (getenv('MAILPORT')) { define('PHPMAILERPORT', (int) getenv('MAILPORT')); }
if (getenv('MAILUSER')) { $phpmailer_smtpuser = getenv('MAILUSER'); }
if (getenv('MAILPASSWORD')) { $phpmailer_smtppassword = getenv('MAILPASSWORD'); }
if (getenv('MAILSECURE')) { define('PHPMAILER_SECURE', getenv('MAILSECURE')); }
if (is_file('/data/config-extra.php')) { include '/data/config-extra.php'; }
