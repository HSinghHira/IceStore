# NetBird gateway, from upstream's nginx example (getting-started.sh
# render_nginx_conf) without TLS. @...@ words are filled in by icestore-init.
upstream netbird_server {
    server 127.0.0.1:8081;
    keepalive 10;
}

server {
    listen 8080;
    http2 on;
    server_name _;
    absolute_redirect off;

    include /etc/nginx/http.d/guard.inc;
    include /etc/nginx/http.d/https-note.inc;

    # Long-lived gRPC and WebSocket connections
    client_header_timeout 1d;
    client_body_timeout 1d;
    client_max_body_size 16m;

    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto @SCHEME@;
    proxy_set_header X-Forwarded-Host $http_host;
    grpc_set_header X-Real-IP $remote_addr;
    grpc_set_header X-Forwarded-For $proxy_add_x_forwarded_for;

    # Relay and WebSocket proxy
    location ~ ^/(relay|ws-proxy/) {
        proxy_pass http://netbird_server;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_set_header Host $http_host;
        proxy_read_timeout 1d;
        proxy_send_timeout 1d;
    }

    # Signal and management (gRPC)
    location ~ ^/(signalexchange\.SignalExchange|management\.ManagementService|management\.ProxyService)/ {
        grpc_pass grpc://netbird_server;
        grpc_read_timeout 1d;
        grpc_send_timeout 1d;
        grpc_socket_keepalive on;
    }

    # REST API and the built-in sign-in server
    location ~ ^/(api|oauth2)(/|$) {
        proxy_pass http://netbird_server;
        proxy_http_version 1.1;
        proxy_set_header Connection "";
        proxy_set_header Host $http_host;
    }

    # Dashboard (everything else), as the dashboard image serves it
    root /usr/share/nginx/html;
    location = /netbird.wasm {
        default_type application/wasm;
    }
    location = /ironrdp-pkg/ironrdp_web_bg.wasm {
        default_type application/wasm;
    }
    location / {
        include /etc/nginx/http.d/https-note-redirect.inc;
        try_files $uri $uri.html $uri/ =404;
        add_header Cache-Control "no-store, no-cache, must-revalidate, proxy-revalidate, max-age=0" always;
        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header Content-Security-Policy "default-src 'self' 'unsafe-inline' 'unsafe-eval' data: blob: ws: wss: https:;" always;
        add_header Last-Modified "";
        expires off;
    }
    error_page 404 /404.html;
    location = /404.html {
        internal;
    }
}
