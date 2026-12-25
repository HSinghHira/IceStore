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
        client_max_body_size 1g;
        underscores_in_headers on;

        # Static files, served from the data folder like upstream's Caddy does.
        location /static/ {
            include /etc/nginx/mime.types;
            alias /data/inventree/static/;
            add_header Access-Control-Allow-Origin *;
            expires 7d;
        }
        # Uploaded files: only for signed-in users; InvenTree's /auth/ answers
        # 200 or 401 for the browser's session.
        location /media/ {
            include /etc/nginx/mime.types;
            auth_request /_auth;
            alias /data/inventree/media/;
            add_header Content-Disposition attachment;
        }
        location = /_auth {
            internal;
            proxy_pass http://127.0.0.1:8000/auth/;
            proxy_pass_request_body off;
            proxy_set_header Content-Length "";
            proxy_set_header Host $http_host;
            proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
            proxy_set_header X-Original-URI $request_uri;
        }

        location / {
            proxy_pass http://127.0.0.1:8000;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection $connection_upgrade;
            proxy_set_header Host $http_host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
            proxy_read_timeout 3600s;
            proxy_send_timeout 3600s;
            proxy_request_buffering off;
            proxy_buffer_size 32k;
            proxy_buffers 16 64k;
        }

    }
}
