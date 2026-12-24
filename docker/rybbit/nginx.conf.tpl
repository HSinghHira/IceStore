user www-data;
worker_processes 2;
pid /run/nginx-aio.pid;
error_log /dev/stderr warn;

events {
    worker_connections 1024;
}

http {
    access_log off;

    # Pass on X-Forwarded-Proto from a reverse proxy in front (https), else
    # the scheme of this request.
    map $http_x_forwarded_proto $proxy_x_forwarded_proto {
        default $http_x_forwarded_proto;
        ''      $scheme;
    }

    map $http_upgrade $connection_upgrade {
        default upgrade;
        ''      close;
    }

    # Shared by every location (a location that sets its own headers would
    # drop these). $aio_origin is set in the server block below.
    proxy_http_version 1.1;
    proxy_set_header Host $http_host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection $connection_upgrade;
    proxy_set_header Origin $aio_origin;

    server {
        listen @GATEWAY_PORT@;
        @EXTRA_LISTEN@

        # The backend only accepts sign-ins and changes from BASE_URL's
        # origin. A browser on the same page as this server (any address
        # it was opened at) is told apart from other sites by its Origin
        # matching the Host, and is handed to the backend as BASE_URL's
        # origin, so Rybbit works from any address without setting
        # PUBLIC_URL. Other origins pass through unchanged.
        set $aio_origin $http_origin;
        if ($http_origin = "$proxy_x_forwarded_proto://$http_host") {
            set $aio_origin "@BASE_ORIGIN@";
        }

        # Upstream's Caddyfile: request_body max_size 50MiB.
        client_max_body_size 50m;
        gzip on;
        gzip_proxied any;
        gzip_types text/plain text/css application/json application/javascript text/javascript image/svg+xml;

        # Upstream's Caddyfile: /api/* to the backend (its routes keep /api).
        location /api/ {
            proxy_pass http://127.0.0.1:3001;
            proxy_buffering off;
            proxy_read_timeout 3600s;
            proxy_send_timeout 3600s;
        }

        # OAuth/OIDC discovery documents for MCP clients, served by the backend.
        location ~ ^/\.well-known/(oauth-|openid-configuration) {
            proxy_pass http://127.0.0.1:3001;
        }

        # Everything else is the web app, which checks Origin against Host
        # itself, so it gets the browser's own Origin.
        location / {
            set $aio_origin $http_origin;
            proxy_pass http://127.0.0.1:3002;
            proxy_read_timeout 300s;
        }
    }
}
