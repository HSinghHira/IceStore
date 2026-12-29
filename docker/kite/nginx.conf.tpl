user www-data;
worker_processes 2;
pid /run/nginx-aio.pid;
error_log /dev/stderr warn;

events {
    worker_connections 1024;
}

http {
    access_log off;

    map $http_x_forwarded_proto $proxy_x_forwarded_proto {
        default $http_x_forwarded_proto;
        ''      $scheme;
    }

    map $http_upgrade $connection_upgrade {
        default upgrade;
        ''      close;
    }

    server {
        listen @GATEWAY_PORT@;
        @EXTRA_LISTEN@
        include @GUARD_FILE@;

        # Kite's own max_asset_size decides (25 MB in /data/kite/kite.toml).
        client_max_body_size 64m;

        proxy_set_header Host $http_host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;

        # Kite: API (/v1), webhooks, and the web app.
        location / {
            proxy_pass http://127.0.0.1:8081;
            proxy_http_version 1.1;
            proxy_read_timeout 300s;
            error_page 502 503 504 = @not_ready;
        }

        # Kite is not answering: it waits for the Discord login, or is still
        # starting. 200, so the healthcheck and the CREDENTIALS banner go on.
        location @not_ready {
            default_type text/html;
            return 200 '<!doctype html><meta charset="utf-8"><meta http-equiv="refresh" content="15"><title>Kite is starting</title><body style="font-family:sans-serif;max-width:40em;margin:3em auto;line-height:1.5"><h1>Kite is not running yet</h1><p>If you just installed it, Kite needs your own Discord application first:</p><ol><li>Open <a href="https://discord.com/developers/applications">the Discord Developer Portal</a> and create an application.</li><li>Under OAuth2, add both redirects: <code>@PUBLIC_URL@/v1/auth/login/callback</code> and <code>@PUBLIC_URL@/v1/auth/install/callback</code></li><li>Copy the Client ID and Client Secret into KITE_DISCORD__CLIENT_ID and KITE_DISCORD__CLIENT_SECRET in the Kite app settings in ZimaOS, and save.</li></ol><p>If you already did this, Kite is still starting. This page reloads by itself.</p></body>';
        }
    }
}
