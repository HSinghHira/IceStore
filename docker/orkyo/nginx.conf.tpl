user www-data;
worker_processes 2;
pid /run/nginx-aio.pid;
error_log /dev/stderr warn;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    types { application/manifest+json webmanifest; }
    default_type application/octet-stream;
    access_log off;
    sendfile on;

    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml text/javascript image/svg+xml;

    # Behind a reverse proxy $scheme is always http; pass its value on.
    map $http_x_forwarded_proto $proxy_x_forwarded_proto {
        default $http_x_forwarded_proto;
        ''      $scheme;
    }

    server {
        listen @GATEWAY_PORT@;
        @EXTRA_LISTEN@
        include @GUARD_FILE@;
        root /opt/orkyo-web;
        index index.html;
        charset utf-8;

        # Shared by every proxied location (upstream frontend/nginx/default.conf).
        proxy_http_version 1.1;
        proxy_set_header Host $http_host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
        proxy_set_header CF-Connecting-IP "";

        location = /__runtime_config.js {
            expires -1;
            add_header Cache-Control "no-store, no-cache, must-revalidate";
        }

        location = /index.html {
            add_header Cache-Control "no-cache";
        }

        location ~* \.(js|css)$ {
            expires 1y;
            add_header Cache-Control "public, immutable";
        }

        location ~* \.(png|jpg|jpeg|gif|ico|svg|woff|woff2|webp)$ {
            expires 1y;
            add_header Cache-Control "public, immutable";
        }

        # The API's own health (upstream's frontend answers a static OK here;
        # this one is only green once the API is up).
        location = /health {
            proxy_pass http://127.0.0.1:5000/health;
        }

        location /api/ {
            proxy_pass http://127.0.0.1:5000/api/;
            proxy_read_timeout 300s;
        }

        # Data Transfer import: the only routes with a large body; streamed
        # server-sent events, not buffered.
        location = /api/admin/transfer/import {
            proxy_pass http://127.0.0.1:5000/api/admin/transfer/import;
            client_max_body_size 100m;
            proxy_buffering off;
            proxy_read_timeout 3600s;
        }

        location = /api/admin/transfer/import/validate {
            proxy_pass http://127.0.0.1:5000/api/admin/transfer/import/validate;
            client_max_body_size 100m;
        }

        # Keycloak under /auth on the same origin; Keycloak itself serves at /.
        location ^~ /auth/ {
            proxy_pass http://127.0.0.1:8180/;
            proxy_buffer_size 16k;
            proxy_buffers 8 16k;
            proxy_busy_buffers_size 32k;
        }

        location / {
            try_files $uri $uri/ /index.html;
        }
    }
}
