user nginx;
worker_processes 2;
pid /run/nginx-icestore.pid;
error_log /dev/stderr warn;

events {
    worker_connections 1024;
}

http {
    access_log off;
    default_type text/plain;
    include /etc/nginx/mime.types;

    map $http_x_forwarded_proto $proxy_x_forwarded_proto {
        default $http_x_forwarded_proto;
        ''      $scheme;
    }

    map $http_upgrade $connection_upgrade {
        default upgrade;
        ''      close;
    }

    # 1 = send this request on the http port to the https port. Not for
    # localhost (the editor works there over http, and the healthcheck uses
    # it) and not when a reverse proxy says which scheme it used.
    map "$http_x_forwarded_proto|$host" $icestore_to_https {
        default 1;
        "~^[^|]+\|" 0;
        "~*^\|(localhost|127\.0\.0\.1|\[::1\])$" 0;
    }

    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection $connection_upgrade;
    proxy_set_header Host $http_host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $proxy_x_forwarded_proto;

    # Video files never pass through the server (they stay in the browser),
    # so the body limit only covers feedback and sign-in requests.
    client_max_body_size 10m;

    # http: for localhost and reverse proxies; everyone else is sent to https.
    server {
        listen @GATEWAY_PORT@;
        @HTTPS_REDIRECT@

        location / {
            proxy_pass http://127.0.0.1:3000;
            proxy_read_timeout 300s;
            proxy_buffer_size 32k;
            proxy_buffers 16 64k;
        }
    }

    # https with the certificate in /data/state/tls (self-signed unless you
    # put your own there).
    server {
        listen @TLS_PORT@ ssl;
        ssl_certificate @TLS_CERT@;
        ssl_certificate_key @TLS_KEY@;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_session_cache shared:icestore_ssl:1m;

        location / {
            proxy_pass http://127.0.0.1:3000;
            proxy_read_timeout 300s;
            proxy_buffer_size 32k;
            proxy_buffers 16 64k;
        }
    }
}
