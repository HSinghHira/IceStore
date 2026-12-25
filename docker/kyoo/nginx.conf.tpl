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
        client_max_body_size 2g;
        underscores_in_headers on;

        include /etc/nginx/mime.types;
        root /opt/kyoo-web;
        gzip_static on;
        gzip_vary on;
        # Traefik's forwardauth: auth turns the cookie, token or API key into a
        # signed JWT, which goes on to the service in the Authorization header.
        location = /_kyoo_auth {
            internal;
            proxy_pass http://127.0.0.1:4568/auth/jwt;
            proxy_pass_request_body off;
            proxy_set_header Content-Length "";
            proxy_set_header Host $http_host;
            proxy_set_header X-Forwarded-Method $request_method;
            proxy_set_header X-Forwarded-Uri $request_uri;
            proxy_set_header X-Forwarded-Host $http_host;
            proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        }
        location ~ ^/(auth/|\.well-known/) {
            proxy_pass http://127.0.0.1:4568;
            proxy_http_version 1.1;
            proxy_set_header Host $http_host;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
            # Presigned links are checked against these; only the auth step may set them.
            proxy_set_header X-Forwarded-Uri "";
            proxy_set_header X-Forwarded-Method "";
        }
        location /api/ {
            auth_request /_kyoo_auth;
            auth_request_set $kyoo_jwt $upstream_http_authorization;
            proxy_set_header Authorization $kyoo_jwt;
            proxy_pass http://127.0.0.1:3567;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection $connection_upgrade;
            proxy_set_header Host $http_host;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
            proxy_read_timeout 3600s;
        }
        location /swagger {
            proxy_pass http://127.0.0.1:3567;
            proxy_set_header Host $http_host;
        }
        location /scanner/ {
            auth_request /_kyoo_auth;
            auth_request_set $kyoo_jwt $upstream_http_authorization;
            proxy_set_header Authorization $kyoo_jwt;
            proxy_pass http://127.0.0.1:4389;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection $connection_upgrade;
            proxy_set_header Host $http_host;
            proxy_read_timeout 3600s;
        }
        location /video {
            auth_request /_kyoo_auth;
            auth_request_set $kyoo_jwt $upstream_http_authorization;
            proxy_set_header Authorization $kyoo_jwt;
            proxy_pass http://127.0.0.1:7666;
            proxy_http_version 1.1;
            proxy_set_header Host $http_host;
            proxy_buffering off;
            proxy_read_timeout 3600s;
        }
        location / {
            add_header Cross-Origin-Opener-Policy same-origin;
            add_header Cross-Origin-Embedder-Policy credentialless;
            try_files $uri $uri/ /index.html;
        }
        location = /index.html {
            add_header Cross-Origin-Opener-Policy same-origin;
            add_header Cross-Origin-Embedder-Policy credentialless;
            add_header Cache-Control "no-cache";
        }
        location /_expo/static/ {
            add_header Cross-Origin-Opener-Policy same-origin;
            add_header Cross-Origin-Embedder-Policy credentialless;
            add_header Cache-Control "public, max-age=31536000, immutable";
        }

    }
}
