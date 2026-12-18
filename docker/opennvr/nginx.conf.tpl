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

    # From upstream's nginx/opennvr.conf, over plain http on one port, with
    # every backend on 127.0.0.1. MediaMTX serves HLS and WebRTC signalling
    # with its own certificate inside the container, so those two locations
    # talk https to it without checking the certificate, like upstream.
    server {
        listen @GATEWAY_PORT@;
        @EXTRA_LISTEN@
        client_max_body_size 256M;

        gzip on;
        gzip_comp_level 5;
        gzip_min_length 1024;
        gzip_vary on;
        gzip_proxied any;
        gzip_types application/json application/javascript text/css text/plain
                   application/manifest+json image/svg+xml;

        proxy_http_version 1.1;
        proxy_set_header Host              $http_host;
        proxy_set_header X-Real-IP         $remote_addr;
        proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
        proxy_set_header X-Forwarded-Host  $http_host;

        location = /healthz {
            access_log off;
            add_header Content-Type text/plain;
            return 200 "ok\n";
        }

        # WHEP signalling. The media itself goes straight to MediaMTX on the
        # WebRTC port (7289, UDP and TCP).
        location /webrtc/ {
            rewrite ^/webrtc/(.*)$ /$1 break;
            proxy_pass https://127.0.0.1:8889;
            proxy_ssl_verify off;
        }

        # LL-HLS asks for gap.mp4 when a part is missing; answer at once.
        location ~ ^/hls/[^/]+/gap\.mp4$ {
            return 404;
        }

        location /hls/ {
            rewrite ^/hls/(.*)$ /$1 break;
            proxy_pass https://127.0.0.1:8888;
            proxy_ssl_verify off;
            proxy_buffering off;
            proxy_read_timeout 30s;
        }

        # Recordings playback: only /get and /list.
        location = /playback/get {
            rewrite ^ /get break;
            proxy_pass http://127.0.0.1:9996;
            proxy_buffering on;
            proxy_read_timeout 300;
        }

        location = /playback/list {
            rewrite ^ /list break;
            proxy_pass http://127.0.0.1:9996;
            proxy_buffering on;
            proxy_read_timeout 300;
        }

        # Everything else: core (web UI, API, server-sent events).
        location / {
            proxy_pass http://127.0.0.1:8000;
            proxy_set_header Host              $http_host;
            proxy_set_header X-Real-IP         $remote_addr;
            proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
            proxy_set_header X-Forwarded-Host  $http_host;
            proxy_set_header Upgrade           $http_upgrade;
            proxy_set_header Connection        $connection_upgrade;
            proxy_buffering off;
            proxy_cache off;
            proxy_read_timeout 86400;
            proxy_send_timeout 86400;
        }
    }
}
