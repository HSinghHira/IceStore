# Sign-in in front of Docmost MCP (app on 8002). icestore-init fills in
# @MCP_TOKEN@ and writes this to /etc/nginx/conf.d/docmost-mcp.conf on every
# start.
# The token is longer than the default map key size.
map_hash_bucket_size 128;

map $http_authorization $icestore_bearer_ok {
    "Bearer @MCP_TOKEN@" 1;
    default 0;
}

server {
    listen 8000 default_server;
    client_max_body_size 20m;

    proxy_http_version 1.1;
    proxy_set_header Host $http_host;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_buffering off;
    proxy_cache off;
    proxy_read_timeout 1h;

    # The settings page and its API: a password.
    location / {
        auth_basic "Docmost MCP";
        auth_basic_user_file /run/icestore/htpasswd;
        proxy_pass http://127.0.0.1:8002;
    }

    location = /healthz {
        proxy_pass http://127.0.0.1:8002;
    }

    # MCP for AI clients: the bearer token.
    location ~ ^/(mcp|sse|messages)(/|$) {
        if ($icestore_bearer_ok = 0) {
            add_header WWW-Authenticate 'Bearer realm="docmost-mcp"' always;
            return 401;
        }
        proxy_set_header Authorization "";
        proxy_pass http://127.0.0.1:8002;
    }
}
