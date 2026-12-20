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

        # The "set PUBLIC_URL" note while PUBLIC_URL still says localhost
        # (written by aio-init; empty once it is set).
        include @GUARD_FILE@;

        # Compliance reports from agents can be up to 20 MB (COMPLIANCE_BODY_LIMIT).
        client_max_body_size 50M;

        # PatchMon serves the web app, the API, agent downloads and the agent,
        # SSH-terminal and RDP websockets all on 3000. The server checks the
        # Host header against CORS_ORIGIN (aio-init sets it from PUBLIC_URL),
        # so the browser's own Host is passed through unchanged. Terminal and
        # RDP sessions stay open for a long time.
        location / {
            proxy_pass http://127.0.0.1:3000;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection $connection_upgrade;
            proxy_set_header Host $http_host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;
            proxy_read_timeout 3600s;
            proxy_send_timeout 3600s;
            proxy_buffering off;
        }
    }
}
