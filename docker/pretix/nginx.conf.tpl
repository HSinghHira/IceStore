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

        # pretix answers 400 to hosts it doesn't know (like 127.0.0.1, which the
        # health check and the CREDENTIALS banner use); localhost is always known.
        location = /healthcheck/ {
            proxy_pass http://127.0.0.1:8000;
            proxy_set_header Host localhost;
        }
        # Static and uploaded files, as the pretix image's own nginx serves them.
        location ^~ /media/cachedfiles { return 404; }
        location ^~ /media/invoices { return 404; }
        location /media/ {
            include /etc/nginx/mime.types;
            alias /data/pretix/media/;
            expires 7d;
        }
        location = /static/staticfiles.json { return 404; }
        location = /static/CACHE/manifest.json { return 404; }
        location /static/ {
            include /etc/nginx/mime.types;
            alias /opt/rootfs/web/pretix/src/pretix/static.dist/;
            expires 365d;
            add_header Cache-Control "public";
            add_header Access-Control-Allow-Origin "*";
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
